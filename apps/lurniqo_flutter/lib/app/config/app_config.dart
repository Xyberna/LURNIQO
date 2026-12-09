import 'package:flutter/foundation.dart';

/// Build-time configuration for the LURNIQO client.
///
/// The API location is supplied with `--dart-define=LURNIQO_API_URL=...`.
/// The default is the local loopback backend used in development. Production
/// builds must set the Tailscale-facing HTTPS origin instead of relying on the
/// default.
@immutable
class AppConfig {
  const AppConfig({required this.apiBaseUrl});

  /// Absolute HTTP(S) base URL of the LURNIQO Serverpod API, with a trailing
  /// slash.
  final Uri apiBaseUrl;

  static const defaultApiUrl = 'http://127.0.0.1:8006/';

  static const apiUrlEnvironmentKey = 'LURNIQO_API_URL';

  factory AppConfig.fromEnvironment() {
    const raw = String.fromEnvironment(
      apiUrlEnvironmentKey,
      defaultValue: defaultApiUrl,
    );
    return AppConfig.fromUrl(raw);
  }

  factory AppConfig.fromUrl(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw ArgumentError.value(
        raw,
        apiUrlEnvironmentKey,
        'must be an absolute http(s) URL',
      );
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw ArgumentError.value(
        raw,
        apiUrlEnvironmentKey,
        'must use the http or https scheme',
      );
    }
    return AppConfig(
      apiBaseUrl: uri.replace(
        path: uri.path.isEmpty || uri.path.endsWith('/')
            ? (uri.path.isEmpty ? '/' : uri.path)
            : '${uri.path}/',
      ),
    );
  }

  /// True on Flutter web, where the OIDC token endpoint is subject to the
  /// provider's CORS policy.
  bool get isWeb => kIsWeb;
}
