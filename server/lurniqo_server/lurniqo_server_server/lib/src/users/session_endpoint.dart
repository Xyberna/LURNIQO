import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../runtime/lurniqo_runtime.dart';

/// Authenticated session information for the signed-in caller.
class SessionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<LurniqoSessionInfo> me(Session session) async {
    final authentication = session.authenticated;
    if (authentication == null) {
      throw NotAuthorizedException(
        reason: AuthenticationFailureReason.unauthenticated,
      );
    }

    final runtime = lurniqoRuntime;
    final principal = await runtime.profiles.principalForUserId(
      session,
      UuidValue.withValidation(authentication.userIdentifier),
    );
    if (principal == null) {
      // The profile was disabled or removed after the token was issued.
      throw NotAuthorizedException(
        reason: AuthenticationFailureReason.insufficientAccess,
      );
    }

    final roles = principal.roles.toList()..sort();
    final permissions = principal.permissions.toList()..sort();

    return LurniqoSessionInfo(
      userId: principal.userId.toString(),
      displayName: principal.displayName,
      email: principal.email,
      emailVerified: principal.emailVerified,
      status: principal.status,
      roles: roles,
      permissions: permissions,
      identityConfigured: runtime.config.identityConfigured,
      tokenExpiresAt: principal.tokenExpiresAt,
    );
  }
}
