import 'package:lurniqo_server_client/lurniqo_server_client.dart';

/// Read-only identity surface used by the app shell.
///
/// Keeping this behind an interface lets widget tests provide deterministic
/// responses without starting a backend.
abstract interface class IdentityGateway {
  Future<IdentityConfiguration> configuration();

  Future<LurniqoSessionInfo> me();
}

/// Production implementation backed by the generated Serverpod client.
class ServerpodIdentityGateway implements IdentityGateway {
  const ServerpodIdentityGateway(this._client);

  final Client _client;

  @override
  Future<IdentityConfiguration> configuration() =>
      _client.identity.configuration();

  @override
  Future<LurniqoSessionInfo> me() => _client.session.me();
}
