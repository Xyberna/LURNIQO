import 'dart:convert';

import 'package:jose/jose.dart';

import '../config/lurniqo_config.dart';
import 'identity_models.dart';
import 'jwks_provider.dart';

/// Verifies XyberIdentity access tokens for every protected request.
///
/// The verifier is deliberately strict:
/// - RS256 only; no `none` or HMAC algorithms.
/// - signature checked against a key selected from the configured JWKS.
/// - exact issuer match, audience containment, expiry and not-before checks.
/// - a non-empty subject is mandatory.
///
/// Revocation beyond token expiry depends on the provider's token lifetime and
/// on server-side introspection once client credentials are registered. This is
/// documented as an outstanding integration item rather than claimed as done.
class TokenVerifier implements IdentityVerifier {
  TokenVerifier({
    required this.config,
    required this.keys,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final LurniqoConfig config;
  final JwksProvider keys;
  final DateTime Function() _clock;

  static const _maxTokenLength = 16 * 1024;
  static const _maxSubjectLength = 255;

  @override
  Future<VerifiedIdentity> verify(String token) async {
    if (!config.identityConfigured) {
      throw const IdentityNotConfiguredException();
    }

    if (token.isEmpty || token.length > _maxTokenLength) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token has an invalid length.',
      );
    }

    final parts = token.split('.');
    if (parts.length != 3) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token is not a compact JWS.',
      );
    }

    final header = _decodeJsonSegment(parts[0], 'header');
    final algorithm = header['alg'];
    if (algorithm != 'RS256') {
      throw const InvalidTokenException(
        IdentityErrorCode.unsupportedAlgorithm,
        'Only RS256 access tokens are accepted.',
      );
    }

    final critical = header['crit'];
    if (critical != null) {
      throw const InvalidTokenException(
        IdentityErrorCode.unsupportedAlgorithm,
        'Unsupported critical JOSE header.',
      );
    }

    final type = header['typ'];
    if (type != null &&
        type is String &&
        type.toLowerCase() != 'jwt' &&
        type.toLowerCase() != 'at+jwt') {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token has an unsupported type.',
      );
    }

    final keyId = header['kid'];
    if (keyId != null && keyId is! String) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token has an invalid key id.',
      );
    }

    var keySet = await keys.keys();
    var key = _selectKey(keySet, keyId as String?);
    if (key == null) {
      keySet = await keys.keys(forceRefresh: true);
      key = _selectKey(keySet, keyId);
    }
    if (key == null) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidSignature,
        'No trusted signing key matches the access token.',
      );
    }

    try {
      final store = JsonWebKeyStore()..addKey(key);
      final verified = await JsonWebToken.decodeAndVerify(
        token,
        store,
        allowedArguments: const ['RS256'],
      );
      if (verified.isVerified != true) {
        throw const InvalidTokenException(
          IdentityErrorCode.invalidSignature,
          'The access token signature is not valid.',
        );
      }
    } on InvalidTokenException {
      rethrow;
    } on Object catch (_) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidSignature,
        'The access token signature is not valid.',
      );
    }

    // Signature is verified; only now are claims used for authorization.
    final claims = _decodeJsonSegment(parts[1], 'payload');
    return _validateClaims(claims);
  }

  JsonWebKey? _selectKey(JsonWebKeySet keySet, String? keyId) {
    JsonWebKey? single;
    var count = 0;
    for (final key in keySet.keys) {
      if (key.keyType != 'RSA') continue;
      if (key.algorithm != null && key.algorithm != 'RS256') continue;
      if (key.publicKeyUse != null && key.publicKeyUse != 'sig') continue;
      count++;
      single = key;
      if (keyId != null && key.keyId == keyId) return key;
    }
    if (keyId != null) return null;
    return count == 1 ? single : null;
  }

  VerifiedIdentity _validateClaims(Map<String, dynamic> claims) {
    final issuer = claims['iss'];
    if (issuer is! String || issuer != config.identityIssuer.toString()) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidIssuer,
        'The access token issuer is not trusted.',
      );
    }

    final subject = claims['sub'];
    if (subject is! String) {
      throw const InvalidTokenException(
        IdentityErrorCode.missingClaim,
        'The access token has no subject.',
      );
    }
    final trimmedSubject = subject.trim();
    if (trimmedSubject.isEmpty || trimmedSubject.length > _maxSubjectLength) {
      throw const InvalidTokenException(
        IdentityErrorCode.missingClaim,
        'The access token subject is invalid.',
      );
    }

    final audience = _audienceValues(claims['aud']);
    final clientId = config.identityClientId;
    if (clientId == null || !audience.contains(clientId)) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidAudience,
        'The access token is not intended for this client.',
      );
    }

    final expiresAt = _numericDate(claims['exp']);
    if (expiresAt == null) {
      throw const InvalidTokenException(
        IdentityErrorCode.missingClaim,
        'The access token has no expiry.',
      );
    }

    final now = _clock().toUtc();
    final skew = config.identityClockSkew;
    if (!now.isBefore(expiresAt.add(skew))) {
      throw const InvalidTokenException(
        IdentityErrorCode.expiredToken,
        'The access token has expired.',
      );
    }

    final notBefore = _numericDate(claims['nbf']);
    if (notBefore != null && now.add(skew).isBefore(notBefore)) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token is not valid yet.',
      );
    }

    final issuedAt = _numericDate(claims['iat']);
    if (issuedAt != null && issuedAt.isAfter(now.add(skew))) {
      throw const InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token was issued in the future.',
      );
    }

    final emailVerified = claims['email_verified'] == true;
    final rawEmail = claims['email'];
    final email = rawEmail is String && rawEmail.length <= 320
        ? rawEmail.trim()
        : null;

    final rawName = claims['name'] ?? claims['preferred_username'];
    String? displayName;
    if (rawName is String) {
      final trimmed = rawName.trim();
      if (trimmed.isNotEmpty) {
        displayName = trimmed.length <= 200
            ? trimmed
            : trimmed.substring(0, 200);
      }
    }

    final rawJti = claims['jti'];

    return VerifiedIdentity(
      subject: trimmedSubject,
      issuer: issuer,
      audience: clientId,
      expiresAt: expiresAt,
      issuedAt: issuedAt,
      displayName: displayName,
      email: email == null || email.isEmpty ? null : email,
      emailVerified: emailVerified,
      tokenId: rawJti is String && rawJti.length <= 255 ? rawJti : null,
    );
  }

  Set<String> _audienceValues(Object? value) {
    if (value is String && value.isNotEmpty) return {value};
    if (value is List) {
      return {
        for (final item in value)
          if (item is String && item.isNotEmpty) item,
      };
    }
    return const {};
  }

  DateTime? _numericDate(Object? value) {
    if (value is! num || !value.isFinite) return null;
    final milliseconds = (value * 1000).round();
    if (milliseconds < 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }

  Map<String, dynamic> _decodeJsonSegment(String segment, String label) {
    try {
      final bytes = base64Url.decode(base64Url.normalize(segment));
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      return decoded;
    } on Object catch (_) {
      throw InvalidTokenException(
        IdentityErrorCode.invalidToken,
        'The access token $label is not valid JSON.',
      );
    }
  }
}
