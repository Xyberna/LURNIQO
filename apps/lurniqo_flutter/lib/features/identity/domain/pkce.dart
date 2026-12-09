import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// A PKCE verifier and its S256 challenge (RFC 7636).
class PkcePair {
  const PkcePair({
    required this.verifier,
    required this.challenge,
    this.method = 'S256',
  });

  final String verifier;
  final String challenge;
  final String method;
}

/// Pure PKCE helpers used by the XyberIdentity authorization-code flow.
///
/// These functions contain no platform or network code so they can be tested
/// deterministically and reused by mobile and web entry points.
abstract final class Pkce {
  static const _verifierLength = 64;
  static const _stateLength = 32;
  static const _unreserved =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

  /// Creates a cryptographically random verifier and its S256 challenge.
  static PkcePair generate({Random? random}) {
    final rng = random ?? Random.secure();
    final verifier = _randomString(_verifierLength, rng);
    return PkcePair(verifier: verifier, challenge: challengeFor(verifier));
  }

  /// Computes the base64url-encoded SHA-256 challenge without padding.
  static String challengeFor(String verifier) {
    final digest = sha256.convert(ascii.encode(verifier));
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }

  /// A random, opaque value for the OAuth `state` parameter.
  static String generateState({Random? random}) =>
      _randomString(_stateLength, random ?? Random.secure());

  static String _randomString(int length, Random rng) => List.generate(
    length,
    (_) => _unreserved[rng.nextInt(_unreserved.length)],
    growable: false,
  ).join();
}

/// Builds the authorization-code request URL for a public OIDC client.
///
/// No client secret is ever included. The resulting URL is opened in a trusted
/// browser or platform auth session, never in an embedded credential form.
Uri buildAuthorizationUrl({
  required Uri authorizationEndpoint,
  required String clientId,
  required Uri redirectUri,
  required List<String> scopes,
  required String state,
  required PkcePair pkce,
  String? nonce,
}) {
  if (clientId.trim().isEmpty) {
    throw ArgumentError.value(clientId, 'clientId', 'must not be empty');
  }
  if (scopes.isEmpty) {
    throw ArgumentError.value(scopes, 'scopes', 'must not be empty');
  }
  if (state.trim().isEmpty) {
    throw ArgumentError.value(state, 'state', 'must not be empty');
  }
  if (pkce.method != 'S256') {
    throw ArgumentError.value(
      pkce.method,
      'pkce.method',
      'only S256 is supported',
    );
  }

  final parameters = <String, String>{
    ...authorizationEndpoint.queryParameters,
    'response_type': 'code',
    'client_id': clientId,
    'redirect_uri': redirectUri.toString(),
    'scope': scopes.join(' '),
    'state': state,
    'code_challenge': pkce.challenge,
    'code_challenge_method': pkce.method,
    if (nonce != null && nonce.isNotEmpty) 'nonce': nonce,
  };

  return authorizationEndpoint.replace(queryParameters: parameters);
}
