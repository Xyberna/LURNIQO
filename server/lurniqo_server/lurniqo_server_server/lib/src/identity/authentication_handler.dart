import 'package:serverpod/serverpod.dart';

import '../identity/identity_models.dart';
import '../users/profile_service.dart';

/// Serverpod authentication handler backed by XyberIdentity access tokens.
///
/// The bearer token is verified on every call. The resulting Serverpod
/// `userIdentifier` is the local LURNIQO user id, never the raw provider
/// subject, and the granted scopes are the local permission catalogue entries
/// for the user's database roles.
///
/// Any verification failure returns `null`, which Serverpod treats as an
/// unauthenticated request. Authorization therefore fails closed.
class XyberIdentityAuthenticationHandler {
  XyberIdentityAuthenticationHandler({
    required this.verifier,
    required this.profiles,
  });

  final IdentityVerifier verifier;
  final ProfileService profiles;

  Future<AuthenticationInfo?> handle(Session session, String token) async {
    try {
      final identity = await verifier.verify(token);
      final snapshot = await profiles.ensureProfile(session, identity);

      if (!snapshot.isActive) {
        session.log(
          'Rejected token for inactive local account ${snapshot.user.id}.',
          level: LogLevel.warning,
        );
        return null;
      }

      return AuthenticationInfo(
        snapshot.user.id.toString(),
        {for (final permission in snapshot.permissions) Scope(permission)},
        authId: identity.tokenId ?? 'xyber:${identity.subject}',
      );
    } on IdentityException catch (error) {
      session.log(
        'Rejected identity token: ${error.code}.',
        level: LogLevel.warning,
      );
      return null;
    } on Object catch (error, stackTrace) {
      // Never turn an unexpected identity/database failure into access.
      session.log(
        'Identity authentication failed unexpectedly.',
        level: LogLevel.error,
        exception: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
