import 'package:lurniqo_server_client/lurniqo_server_client.dart';

/// Holds the current bearer access token for Serverpod requests.
///
/// Only access tokens obtained from a verified OIDC login are placed here. The
/// token is never logged or persisted by this class; durable secure storage is
/// added together with the platform login flow.
class SessionTokenStore implements ClientAuthKeyProvider {
  String? _token;

  String? get token => _token;

  bool get hasToken => _token != null && _token!.isNotEmpty;

  set token(String? value) {
    final trimmed = value?.trim();
    _token = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  void clear() => _token = null;

  @override
  Future<String?> get authHeaderValue async =>
      hasToken ? wrapAsBearerAuthHeaderValue(_token!) : null;
}
