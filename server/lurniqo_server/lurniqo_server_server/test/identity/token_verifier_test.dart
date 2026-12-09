import 'dart:convert';

import 'package:jose/jose.dart';
import 'package:lurniqo_server_server/src/config/lurniqo_config.dart';
import 'package:lurniqo_server_server/src/identity/identity_models.dart';
import 'package:lurniqo_server_server/src/identity/jwks_provider.dart';
import 'package:lurniqo_server_server/src/identity/token_verifier.dart';
import 'package:test/test.dart';

class _StaticJwksProvider implements JwksProvider {
  _StaticJwksProvider(this.keySet);

  JsonWebKeySet keySet;
  int calls = 0;
  int forcedRefreshes = 0;

  @override
  Future<JsonWebKeySet> keys({bool forceRefresh = false}) async {
    calls++;
    if (forceRefresh) forcedRefreshes++;
    return keySet;
  }
}

const _issuer = 'https://identity.test';
const _clientId = 'lurniqo-server-test';

LurniqoConfig _config({String? clientId = _clientId}) {
  return LurniqoConfig(
    identityIssuer: Uri.parse(_issuer),
    identityClientId: clientId,
    identityClockSkew: const Duration(seconds: 30),
    identityHttpTimeout: const Duration(seconds: 5),
    jwksCacheTtl: const Duration(minutes: 5),
    allowInsecureIdentityIssuer: true,
  );
}

Map<String, Object?> _validClaims({
  String issuer = _issuer,
  Object audience = _clientId,
  String subject = 'xyber-subject-1',
  DateTime? expiresAt,
}) {
  final now = DateTime.now().toUtc();
  return {
    'iss': issuer,
    'aud': audience,
    'sub': subject,
    'exp':
        (expiresAt ?? now.add(const Duration(minutes: 5)))
            .millisecondsSinceEpoch ~/
        1000,
    'iat': now.millisecondsSinceEpoch ~/ 1000,
    'email': 'learner@example.test',
    'email_verified': true,
    'name': 'Test Learner',
    'jti': 'token-1',
  };
}

String _sign(
  Map<String, Object?> claims, {
  required String kid,
  required JsonWebKey signingKey,
  String algorithm = 'RS256',
}) {
  final builder = JsonWebSignatureBuilder()
    ..jsonContent = claims
    ..setProtectedHeader('typ', 'JWT')
    ..setProtectedHeader('kid', kid)
    ..addRecipient(signingKey, algorithm: algorithm);
  return builder.build().toCompactSerialization();
}

void main() {
  late JsonWebKey signingKey;
  late JsonWebKey publicKey;
  late _StaticJwksProvider jwks;
  late TokenVerifier verifier;

  setUpAll(() {
    final generated = JsonWebKey.generate('RS256', keyBitLength: 2048);
    signingKey = JsonWebKey.fromCryptoKeys(
      privateKey: generated.cryptoKeyPair.privateKey,
      publicKey: generated.cryptoKeyPair.publicKey,
      keyId: 'test-key',
    );
    publicKey = JsonWebKey.fromCryptoKeys(
      publicKey: generated.cryptoKeyPair.publicKey,
      keyId: 'test-key',
    );
  });

  setUp(() {
    jwks = _StaticJwksProvider(JsonWebKeySet.fromKeys([publicKey]));
    verifier = TokenVerifier(config: _config(), keys: jwks);
  });

  group('TokenVerifier accepts', () {
    test('a correctly signed token with trusted claims', () async {
      final token = _sign(
        _validClaims(),
        kid: 'test-key',
        signingKey: signingKey,
      );

      final identity = await verifier.verify(token);

      expect(identity.subject, 'xyber-subject-1');
      expect(identity.issuer, _issuer);
      expect(identity.audience, _clientId);
      expect(identity.email, 'learner@example.test');
      expect(identity.emailVerified, isTrue);
      expect(identity.displayName, 'Test Learner');
      expect(identity.tokenId, 'token-1');
    });

    test('a token with an audience list containing this client', () async {
      final token = _sign(
        _validClaims(audience: ['other-client', _clientId]),
        kid: 'test-key',
        signingKey: signingKey,
      );

      final identity = await verifier.verify(token);

      expect(identity.audience, _clientId);
    });
  });

  group('TokenVerifier rejects', () {
    Future<void> expectCode(String token, String code) async {
      await expectLater(
        verifier.verify(token),
        throwsA(
          isA<IdentityException>().having((e) => e.code, 'code', code),
        ),
      );
    }

    test('an expired token', () async {
      final token = _sign(
        _validClaims(
          expiresAt: DateTime.now().toUtc().subtract(
            const Duration(minutes: 1),
          ),
        ),
        kid: 'test-key',
        signingKey: signingKey,
      );
      await expectCode(token, IdentityErrorCode.expiredToken);
    });

    test('a token with the wrong issuer', () async {
      final token = _sign(
        _validClaims(issuer: 'https://attacker.test'),
        kid: 'test-key',
        signingKey: signingKey,
      );
      await expectCode(token, IdentityErrorCode.invalidIssuer);
    });

    test('a token issued for another client', () async {
      final token = _sign(
        _validClaims(audience: 'another-client'),
        kid: 'test-key',
        signingKey: signingKey,
      );
      await expectCode(token, IdentityErrorCode.invalidAudience);
    });

    test('a token without a subject', () async {
      final claims = _validClaims()..remove('sub');
      final token = _sign(claims, kid: 'test-key', signingKey: signingKey);
      await expectCode(token, IdentityErrorCode.missingClaim);
    });

    test('a token without an expiry', () async {
      final claims = _validClaims()..remove('exp');
      final token = _sign(claims, kid: 'test-key', signingKey: signingKey);
      await expectCode(token, IdentityErrorCode.missingClaim);
    });

    test('a symmetric HS256 token', () async {
      final hmacKey = JsonWebKey.fromJson({
        'kty': 'oct',
        'k': base64Url.encode(List<int>.generate(32, (i) => i)),
        'kid': 'test-key',
      });
      final token = _sign(
        _validClaims(),
        kid: 'test-key',
        signingKey: hmacKey,
        algorithm: 'HS256',
      );
      await expectCode(token, IdentityErrorCode.unsupportedAlgorithm);
    });

    test('an unsigned token', () async {
      final header = base64Url.encode(
        utf8.encode(jsonEncode({'alg': 'none', 'typ': 'JWT'})),
      );
      final body = base64Url.encode(utf8.encode(jsonEncode(_validClaims())));
      await expectCode(
        '$header.$body.',
        IdentityErrorCode.unsupportedAlgorithm,
      );
    });

    test('a token signed by an unknown key', () async {
      final other = JsonWebKey.generate('RS256', keyBitLength: 2048);
      final token = _sign(
        _validClaims(),
        kid: 'unknown-key',
        signingKey: JsonWebKey.fromCryptoKeys(
          privateKey: other.cryptoKeyPair.privateKey,
          publicKey: other.cryptoKeyPair.publicKey,
          keyId: 'unknown-key',
        ),
      );
      await expectCode(token, IdentityErrorCode.invalidSignature);
      expect(
        jwks.forcedRefreshes,
        1,
        reason: 'an unknown kid should force one JWKS refresh',
      );
    });

    test('a tampered payload', () async {
      final token = _sign(
        _validClaims(),
        kid: 'test-key',
        signingKey: signingKey,
      );
      final parts = token.split('.');
      final claims =
          jsonDecode(
                utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
              )
              as Map<String, dynamic>;
      claims['sub'] = 'attacker-subject';
      parts[1] = base64Url.encode(utf8.encode(jsonEncode(claims)));
      await expectCode(parts.join('.'), IdentityErrorCode.invalidSignature);
    });
  });

  test('verification fails closed when no client id is configured', () async {
    final unconfigured = TokenVerifier(
      config: _config(clientId: null),
      keys: jwks,
    );
    final token = _sign(
      _validClaims(),
      kid: 'test-key',
      signingKey: signingKey,
    );

    await expectLater(
      unconfigured.verify(token),
      throwsA(isA<IdentityNotConfiguredException>()),
    );
  });
}
