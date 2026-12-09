import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jose/jose.dart';

import '../config/lurniqo_config.dart';
import 'identity_models.dart';

/// Provides the XyberIdentity signing keys.
abstract interface class JwksProvider {
  /// Returns the current key set, refreshing it when the cache has expired or
  /// when [forceRefresh] is true (for example after an unknown `kid`).
  Future<JsonWebKeySet> keys({bool forceRefresh = false});
}

/// OIDC discovery document subset used by LURNIQO.
class OidcDiscoveryDocument {
  const OidcDiscoveryDocument({
    required this.issuer,
    required this.jwksUri,
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
    required this.userinfoEndpoint,
    required this.revocationEndpoint,
  });

  final Uri issuer;
  final Uri jwksUri;
  final Uri authorizationEndpoint;
  final Uri tokenEndpoint;
  final Uri userinfoEndpoint;
  final Uri? revocationEndpoint;

  static OidcDiscoveryDocument parse(Map<String, dynamic> json) {
    Uri requireUri(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Discovery document is missing "$key".');
      }
      final uri = Uri.tryParse(value);
      if (uri == null || uri.host.isEmpty) {
        throw FormatException('Discovery document has an invalid "$key".');
      }
      return uri;
    }

    Uri? optionalUri(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Discovery document has an invalid "$key".');
      }
      final uri = Uri.tryParse(value);
      if (uri == null || uri.host.isEmpty) {
        throw FormatException('Discovery document has an invalid "$key".');
      }
      return uri;
    }

    return OidcDiscoveryDocument(
      issuer: requireUri('issuer'),
      jwksUri: requireUri('jwks_uri'),
      authorizationEndpoint: requireUri('authorization_endpoint'),
      tokenEndpoint: requireUri('token_endpoint'),
      userinfoEndpoint: requireUri('userinfo_endpoint'),
      revocationEndpoint: optionalUri('revocation_endpoint'),
    );
  }
}

/// Fetches OIDC metadata and JWKS over HTTPS with bounded timeouts and a small
/// in-process cache.
///
/// Failures are surfaced as [IdentityUnavailableException]; callers must fail
/// closed for protected operations.
class HttpOidcJwksProvider implements JwksProvider {
  HttpOidcJwksProvider({
    required this.config,
    http.Client? httpClient,
    DateTime Function()? clock,
  }) : _http = httpClient ?? http.Client(),
       _clock = clock ?? DateTime.now;

  final LurniqoConfig config;
  final http.Client _http;
  final DateTime Function() _clock;

  OidcDiscoveryDocument? _discovery;
  DateTime? _discoveryFetchedAt;

  JsonWebKeySet? _keySet;
  DateTime? _keysFetchedAt;

  Future<JsonWebKeySet>? _pendingKeyFetch;
  Future<OidcDiscoveryDocument>? _pendingDiscoveryFetch;

  @override
  Future<JsonWebKeySet> keys({bool forceRefresh = false}) async {
    final cached = _keySet;
    final fetchedAt = _keysFetchedAt;
    if (!forceRefresh &&
        cached != null &&
        fetchedAt != null &&
        _clock().difference(fetchedAt) < config.jwksCacheTtl) {
      return cached;
    }

    final pending = _pendingKeyFetch;
    if (pending != null) return pending;

    final future = _fetchKeys();
    _pendingKeyFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_pendingKeyFetch, future)) _pendingKeyFetch = null;
    }
  }

  Future<OidcDiscoveryDocument> discovery({bool forceRefresh = false}) async {
    final cached = _discovery;
    final fetchedAt = _discoveryFetchedAt;
    if (!forceRefresh &&
        cached != null &&
        fetchedAt != null &&
        _clock().difference(fetchedAt) < const Duration(hours: 1)) {
      return cached;
    }

    final pending = _pendingDiscoveryFetch;
    if (pending != null) return pending;

    final future = _fetchDiscovery();
    _pendingDiscoveryFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_pendingDiscoveryFetch, future)) {
        _pendingDiscoveryFetch = null;
      }
    }
  }

  Future<JsonWebKeySet> _fetchKeys() async {
    final metadata = await discovery();
    final json = await _getJson(metadata.jwksUri, 'JWKS');

    final keys = json['keys'];
    if (keys is! List || keys.isEmpty) {
      throw const IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        'The identity provider returned an empty JWKS.',
      );
    }

    final JsonWebKeySet keySet;
    try {
      keySet = JsonWebKeySet.fromJson(json);
    } on Object catch (_) {
      throw const IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        'The identity provider returned an invalid JWKS.',
      );
    }

    if (keySet.keys.isEmpty) {
      throw const IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        'The identity provider returned an empty JWKS.',
      );
    }

    _keySet = keySet;
    _keysFetchedAt = _clock();
    return keySet;
  }

  Future<OidcDiscoveryDocument> _fetchDiscovery() async {
    final base = config.identityIssuer.toString().replaceFirst(
      RegExp(r'/$'),
      '',
    );
    final uri = Uri.parse('$base/.well-known/openid-configuration');
    final json = await _getJson(uri, 'OIDC discovery document');

    final OidcDiscoveryDocument document;
    try {
      document = OidcDiscoveryDocument.parse(json);
    } on FormatException catch (error) {
      throw IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        error.message,
      );
    }

    if (document.issuer.toString() != config.identityIssuer.toString()) {
      throw IdentityUnavailableException(
        IdentityErrorCode.invalidIssuer,
        'Discovery issuer does not match the configured issuer.',
      );
    }

    if (document.jwksUri.scheme != 'https' &&
        !config.allowInsecureIdentityIssuer) {
      throw const IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        'The JWKS URI must use HTTPS.',
      );
    }

    _discovery = document;
    _discoveryFetchedAt = _clock();
    return document;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri, String label) async {
    try {
      final response = await _http
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'LURNIQO-Server/0.1 (+identity-verifier)',
            },
          )
          .timeout(config.identityHttpTimeout);

      if (response.statusCode != 200) {
        throw IdentityUnavailableException(
          IdentityErrorCode.providerUnavailable,
          '$label request failed with HTTP ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw IdentityUnavailableException(
          IdentityErrorCode.providerUnavailable,
          '$label was not a JSON object.',
        );
      }
      return decoded;
    } on IdentityUnavailableException {
      rethrow;
    } on TimeoutException {
      throw IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        '$label request timed out.',
      );
    } on Object catch (_) {
      throw IdentityUnavailableException(
        IdentityErrorCode.providerUnavailable,
        '$label could not be fetched.',
      );
    }
  }

  void close() => _http.close();
}
