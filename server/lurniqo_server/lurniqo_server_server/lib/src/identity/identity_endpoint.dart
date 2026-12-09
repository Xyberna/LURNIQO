import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../runtime/lurniqo_runtime.dart';

/// Public metadata the Flutter client needs to start an OIDC PKCE login.
///
/// This endpoint exposes no secret. It deliberately returns configuration even
/// when the deployment has not registered a client yet, with `configured:
/// false`, so the app can render an honest "identity not configured" state
/// instead of failing with a network error.
class IdentityEndpoint extends Endpoint {
  @override
  bool get requireLogin => false;

  Future<IdentityConfiguration> configuration(Session session) async {
    final runtime = lurniqoRuntime;
    final config = runtime.config;

    var providerReachable = false;
    String? authorizationEndpoint;
    String? tokenEndpoint;
    String? userinfoEndpoint;

    try {
      final discovery = await runtime.jwks.discovery();
      authorizationEndpoint = discovery.authorizationEndpoint.toString();
      tokenEndpoint = discovery.tokenEndpoint.toString();
      userinfoEndpoint = discovery.userinfoEndpoint.toString();
      providerReachable = true;
    } on Object catch (error) {
      session.log(
        'XyberIdentity discovery is unavailable: $error',
        level: LogLevel.warning,
      );
    }

    return IdentityConfiguration(
      configured: config.identityConfigured && providerReachable,
      issuer: config.identityIssuer.toString(),
      clientId: config.identityClientId,
      authorizationEndpoint: authorizationEndpoint,
      tokenEndpoint: tokenEndpoint,
      userinfoEndpoint: userinfoEndpoint,
      scopes: const ['openid', 'profile', 'email'],
      pkceMethods: const ['S256'],
      providerReachable: providerReachable,
    );
  }
}
