import 'dart:io';

/// Runtime configuration for the LURNIQO server.
///
/// Non-secret settings come from environment variables so the same build can
/// run on the XYBERNA host without editing source. Secrets belong in
/// `config/passwords.yaml` (git-ignored) or the service manager, never here.
class LurniqoConfig {
  const LurniqoConfig({
    required this.identityIssuer,
    required this.identityClientId,
    required this.identityClockSkew,
    required this.identityHttpTimeout,
    required this.jwksCacheTtl,
    required this.allowInsecureIdentityIssuer,
  });

  /// Verified issuer of XyberIdentity. Defaults to the configured XYBERNA
  /// instance; production may override with `XYBER_IDENTITY_ISSUER`.
  final Uri identityIssuer;

  /// Public OIDC client id registered in XyberIdentity for this deployment.
  /// Null means identity-dependent endpoints fail closed until an operator
  /// registers the client and sets `XYBER_IDENTITY_CLIENT_ID`.
  final String? identityClientId;

  final Duration identityClockSkew;
  final Duration identityHttpTimeout;
  final Duration jwksCacheTtl;

  /// Only for local automated tests against a loopback provider.
  final bool allowInsecureIdentityIssuer;

  static const _defaultIssuer =
      'https://xyberna-old-server-pc.tail787f56.ts.net:8443';

  bool get identityConfigured =>
      identityClientId != null && identityClientId!.trim().isNotEmpty;

  factory LurniqoConfig.fromEnvironment([Map<String, String>? environment]) {
    final env = environment ?? Platform.environment;
    final issuerText =
        _nonEmpty(env['XYBER_IDENTITY_ISSUER']) ?? _defaultIssuer;
    final issuer = Uri.tryParse(issuerText);
    if (issuer == null || !issuer.hasScheme || issuer.host.isEmpty) {
      throw FormatException(
        'XYBER_IDENTITY_ISSUER must be an absolute URL, got "$issuerText".',
      );
    }

    final clientId = _nonEmpty(env['XYBER_IDENTITY_CLIENT_ID']);
    final skewSeconds = _positiveInt(
      env['XYBER_IDENTITY_CLOCK_SKEW_SECONDS'],
      60,
    );
    final timeoutSeconds = _positiveInt(
      env['XYBER_IDENTITY_HTTP_TIMEOUT_SECONDS'],
      5,
    );
    final cacheSeconds = _positiveInt(
      env['XYBER_IDENTITY_JWKS_CACHE_SECONDS'],
      300,
    );
    final allowInsecure = env['XYBER_IDENTITY_ALLOW_INSECURE'] == 'true';

    return LurniqoConfig(
      identityIssuer: issuer,
      identityClientId: clientId,
      identityClockSkew: Duration(seconds: skewSeconds),
      identityHttpTimeout: Duration(seconds: timeoutSeconds),
      jwksCacheTtl: Duration(seconds: cacheSeconds),
      allowInsecureIdentityIssuer: allowInsecure,
    );
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static int _positiveInt(String? value, int fallback) {
    final parsed = int.tryParse(value?.trim() ?? '');
    return parsed == null || parsed <= 0 ? fallback : parsed;
  }

  /// Fails fast when a production identity issuer would be plaintext.
  void validateForProduction() {
    if (identityIssuer.scheme != 'https' && !allowInsecureIdentityIssuer) {
      throw StateError(
        'The XyberIdentity issuer must use HTTPS outside local tests.',
      );
    }
    if (identityIssuer.host.isEmpty) {
      throw StateError('The XyberIdentity issuer has no host.');
    }
  }
}
