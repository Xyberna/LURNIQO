import '../identity/authentication_handler.dart';
import '../identity/jwks_provider.dart';
import '../identity/token_verifier.dart';
import '../users/profile_service.dart';
import '../config/lurniqo_config.dart';

/// Immutable process-wide wiring for the self-hosted LURNIQO backend.
class LurniqoRuntime {
  LurniqoRuntime({
    required this.config,
    required this.jwks,
    required this.verifier,
    required this.profiles,
    required this.authenticationHandler,
  });

  final LurniqoConfig config;
  final HttpOidcJwksProvider jwks;
  final TokenVerifier verifier;
  final ProfileService profiles;
  final XyberIdentityAuthenticationHandler authenticationHandler;

  factory LurniqoRuntime.fromEnvironment() {
    final config = LurniqoConfig.fromEnvironment();
    final jwks = HttpOidcJwksProvider(config: config);
    final verifier = TokenVerifier(config: config, keys: jwks);
    final profiles = ProfileService();
    return LurniqoRuntime(
      config: config,
      jwks: jwks,
      verifier: verifier,
      profiles: profiles,
      authenticationHandler: XyberIdentityAuthenticationHandler(
        verifier: verifier,
        profiles: profiles,
      ),
    );
  }

  Future<void> close() async {
    jwks.close();
  }
}

LurniqoRuntime? _runtime;

/// The runtime initialized by `run()` before the server starts.
///
/// Endpoints run inside the same isolate as the server entrypoint, so this is
/// safe for the single-process deployment model and avoids threading a runtime
/// through every generated connector.
LurniqoRuntime get lurniqoRuntime {
  final runtime = _runtime;
  if (runtime == null) {
    throw StateError('LURNIQO runtime is not initialized.');
  }
  return runtime;
}

void setLurniqoRuntime(LurniqoRuntime runtime) {
  _runtime = runtime;
}

/// Exposed for tests that need a fresh JWKS cache without a server start.
Future<void> resetLurniqoRuntimeForTesting() async {
  await _runtime?.close();
  _runtime = null;
}
