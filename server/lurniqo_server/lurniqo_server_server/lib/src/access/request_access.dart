import 'package:serverpod/serverpod.dart';

/// Request-time access helpers that fail closed.
///
/// Permissions come from the verified session, which is populated by the
/// XyberIdentity authentication handler from local database roles. No value in
/// a request body can add a permission.
abstract final class RequestAccess {
  static AuthenticationInfo requireAuthentication(Session session) {
    final authentication = session.authenticated;
    if (authentication == null) {
      throw NotAuthorizedException(
        reason: AuthenticationFailureReason.unauthenticated,
      );
    }
    return authentication;
  }

  static UuidValue requireUserId(Session session) {
    return UuidValue.withValidation(
      requireAuthentication(session).userIdentifier,
    );
  }

  static bool hasPermission(Session session, String permission) {
    final authentication = session.authenticated;
    if (authentication == null) return false;
    return authentication.scopes.any((scope) => scope.name == permission);
  }

  static void requirePermission(Session session, String permission) {
    if (!hasPermission(session, permission)) {
      throw NotAuthorizedException(
        reason: AuthenticationFailureReason.insufficientAccess,
      );
    }
  }
}
