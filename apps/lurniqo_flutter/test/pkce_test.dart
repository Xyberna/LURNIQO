import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lurniqo_flutter/features/identity/domain/pkce.dart';

void main() {
  group('PKCE', () {
    test('matches the RFC 7636 S256 example vector', () {
      const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';

      expect(
        Pkce.challengeFor(verifier),
        'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
      );
    });

    test('generates an unreserved 64-character verifier', () {
      final pair = Pkce.generate(random: Random(7));

      expect(pair.verifier, hasLength(64));
      expect(pair.verifier, matches(RegExp(r'^[A-Za-z0-9\-._~]+$')));
      expect(pair.challenge, Pkce.challengeFor(pair.verifier));
      expect(pair.challenge, isNot(contains('=')));
      expect(pair.method, 'S256');
    });

    test('generates a non-empty opaque state', () {
      final state = Pkce.generateState(random: Random(11));

      expect(state, hasLength(32));
      expect(state, matches(RegExp(r'^[A-Za-z0-9\-._~]+$')));
    });
  });

  group('authorization URL', () {
    final endpoint = Uri.parse('https://identity.test/authorize');

    test('includes the code challenge and exact redirect URI', () {
      final pkce = Pkce.generate(random: Random(3));
      final uri = buildAuthorizationUrl(
        authorizationEndpoint: endpoint,
        clientId: 'lurniqo-mobile',
        redirectUri: Uri.parse('com.xyberna.lurniqo://oauth/callback'),
        scopes: const ['openid', 'profile', 'email'],
        state: 'state-123',
        pkce: pkce,
        nonce: 'nonce-1',
      );

      final params = uri.queryParameters;
      expect(uri.origin + uri.path, 'https://identity.test/authorize');
      expect(params['response_type'], 'code');
      expect(params['client_id'], 'lurniqo-mobile');
      expect(params['redirect_uri'], 'com.xyberna.lurniqo://oauth/callback');
      expect(params['scope'], 'openid profile email');
      expect(params['state'], 'state-123');
      expect(params['code_challenge'], pkce.challenge);
      expect(params['code_challenge_method'], 'S256');
      expect(params['nonce'], 'nonce-1');
      expect(params.values, isNot(contains(pkce.verifier)));
    });

    test('rejects an empty client id', () {
      expect(
        () => buildAuthorizationUrl(
          authorizationEndpoint: endpoint,
          clientId: ' ',
          redirectUri: Uri.parse('com.xyberna.lurniqo://oauth/callback'),
          scopes: const ['openid'],
          state: 'state-123',
          pkce: Pkce.generate(random: Random(3)),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects an empty scope list', () {
      expect(
        () => buildAuthorizationUrl(
          authorizationEndpoint: endpoint,
          clientId: 'lurniqo-mobile',
          redirectUri: Uri.parse('com.xyberna.lurniqo://oauth/callback'),
          scopes: const [],
          state: 'state-123',
          pkce: Pkce.generate(random: Random(3)),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects a non-S256 challenge method', () {
      expect(
        () => buildAuthorizationUrl(
          authorizationEndpoint: endpoint,
          clientId: 'lurniqo-mobile',
          redirectUri: Uri.parse('com.xyberna.lurniqo://oauth/callback'),
          scopes: const ['openid'],
          state: 'state-123',
          pkce: const PkcePair(
            verifier: 'verifier',
            challenge: 'challenge',
            method: 'plain',
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
