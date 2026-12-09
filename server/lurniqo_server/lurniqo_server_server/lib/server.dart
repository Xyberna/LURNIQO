import 'dart:io';

import 'src/generated/serverpod.dart';
import 'src/runtime/lurniqo_runtime.dart';

/// Starts the self-hosted LURNIQO server.
///
/// The API binds to the loopback address configured in
/// `config/<runMode>.yaml` (port 8006 by default). Public exposure is handled
/// by Tailscale Serve in front of that loopback port; this process never binds
/// to the public interface itself.
void run(List<String> args) async {
  final runtime = LurniqoRuntime.fromEnvironment();

  final pod = Serverpod(
    args,
    authenticationHandler: runtime.authenticationHandler.handle,
  );
  setLurniqoRuntime(runtime);

  if (pod.runMode == ServerpodRunMode.production) {
    // Fail fast on an identity issuer that is not HTTPS. A missing client id is
    // a warning, not a startup failure: the server still needs to serve health
    // checks and the explicitly "not configured" identity metadata.
    runtime.config.validateForProduction();
    if (!runtime.config.identityConfigured) {
      stderr.writeln(
        'WARNING: XYBER_IDENTITY_CLIENT_ID is not set. Protected endpoints will '
        'reject every request until XyberIdentity client registration is done.',
      );
    }
  }

  // Binary storage uses Serverpod's built-in DatabaseCloudStorage for the
  // `public` and `private` ids. No managed or third-party storage provider is
  // registered.
  pod.experimental.shutdownTasks.addTask('lurniqo-runtime', runtime.close);

  await pod.start();
}
