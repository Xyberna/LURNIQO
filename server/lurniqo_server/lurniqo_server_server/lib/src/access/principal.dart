import 'package:serverpod/serverpod.dart';

/// The authenticated LURNIQO identity for a single request.
///
/// This is derived exclusively from a signature-verified XyberIdentity token
/// plus the local LURNIQO database. Nothing here is taken from a client-supplied
/// role, permission or profile value.
class LurniqoPrincipal {
  LurniqoPrincipal({
    required this.userId,
    required this.subject,
    required this.email,
    required this.emailVerified,
    required this.displayName,
    required this.status,
    required Set<String> roles,
    required Set<String> permissions,
    this.tokenExpiresAt,
  }) : roles = Set.unmodifiable(roles),
       permissions = Set.unmodifiable(permissions);

  /// Local LURNIQO user id. This is the identifier used by Serverpod sessions.
  final UuidValue userId;

  /// Stable XyberIdentity subject.
  final String subject;

  final String? email;
  final bool emailVerified;
  final String? displayName;

  /// Local lifecycle status. Protected endpoints are only reachable when this
  /// is `active`.
  final String status;

  final Set<String> roles;
  final Set<String> permissions;

  /// Expiry of the verified access token, when known during authentication.
  final DateTime? tokenExpiresAt;

  bool get isActive => status == AppUserStatus.active;

  bool hasRole(String role) => roles.contains(role);

  bool hasPermission(String permission) =>
      isActive && permissions.contains(permission);

  bool hasAnyPermission(Iterable<String> required) =>
      required.any(hasPermission);

  bool hasAllPermissions(Iterable<String> required) =>
      required.every(hasPermission);
}

/// Lifecycle values for `AppUser.status`.
///
/// Stored as text so new states can be added without a database enum
/// migration. Unknown values are treated as non-active.
abstract final class AppUserStatus {
  static const active = 'active';
  static const disabled = 'disabled';
  static const pendingDeletion = 'pending_deletion';

  static const all = <String>{active, disabled, pendingDeletion};

  static bool isKnown(String value) => all.contains(value);
}
