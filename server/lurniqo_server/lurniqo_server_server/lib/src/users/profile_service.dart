import 'package:serverpod/serverpod.dart';

import '../audit/audit_service.dart';
import '../generated/protocol.dart';
import '../identity/identity_models.dart';
import '../access/permissions.dart';
import '../access/principal.dart';
import '../access/role_service.dart';

/// A local profile plus the authorization data derived from it.
class ProfileSnapshot {
  const ProfileSnapshot({
    required this.user,
    required this.roles,
    required this.permissions,
    required this.created,
  });

  final AppUser user;
  final Set<String> roles;
  final Set<String> permissions;

  /// True when this request created the local profile row.
  final bool created;

  bool get isActive => user.status == AppUserStatus.active;

  LurniqoPrincipal toPrincipal({DateTime? tokenExpiresAt}) {
    return LurniqoPrincipal(
      userId: user.id,
      subject: user.xyberSubject,
      email: user.email,
      emailVerified: user.emailVerified,
      displayName: user.displayName,
      status: user.status,
      roles: roles,
      permissions: permissions,
      tokenExpiresAt: tokenExpiresAt,
    );
  }
}

/// Maps a verified XyberIdentity subject onto a local LURNIQO profile.
///
/// This is the only place local users are created from identity tokens. It is
/// intentionally idempotent because every authenticated request passes through
/// it.
class ProfileService {
  ProfileService({
    this.roles = const RoleService(),
    this.audit = const AuditService(),
    DateTime Function()? clock,
    this.lastSeenWriteInterval = const Duration(minutes: 5),
  }) : _clock = clock ?? DateTime.now;

  final RoleService roles;
  final AuditService audit;
  final DateTime Function() _clock;

  /// Avoids a database write on every authenticated request.
  final Duration lastSeenWriteInterval;

  Future<ProfileSnapshot> ensureProfile(
    Session session,
    VerifiedIdentity identity,
  ) async {
    await roles.ensureCatalogue(session);

    final existing = await AppUser.db.findFirstRow(
      session,
      where: (t) => t.xyberSubject.equals(identity.subject),
    );

    if (existing != null) {
      return _refreshExisting(session, existing, identity);
    }

    final created = await _createProfile(session, identity);
    return created;
  }

  /// Loads a principal for an already-authenticated local user id.
  Future<LurniqoPrincipal?> principalForUserId(
    Session session,
    UuidValue userId, {
    DateTime? tokenExpiresAt,
  }) async {
    final user = await AppUser.db.findById(session, userId);
    if (user == null || user.status != AppUserStatus.active) return null;

    final roleCodes = await roles.rolesForUser(session, userId);
    return LurniqoPrincipal(
      userId: user.id,
      subject: user.xyberSubject,
      email: user.email,
      emailVerified: user.emailVerified,
      displayName: user.displayName,
      status: user.status,
      roles: roleCodes,
      permissions: RolePermissions.forRoles(roleCodes),
      tokenExpiresAt: tokenExpiresAt,
    );
  }

  Future<ProfileSnapshot> _refreshExisting(
    Session session,
    AppUser user,
    VerifiedIdentity identity,
  ) async {
    if (user.status != AppUserStatus.active) {
      await audit.record(
        session,
        action: 'identity.login.denied',
        targetType: 'app_user',
        targetId: user.id.toString(),
        metadata: {'status': user.status},
      );
      throw const IdentityException(
        IdentityErrorCode.accountDisabled,
        'This account is not active.',
      );
    }

    final now = _clock().toUtc();
    var dirty = false;

    // Only a provider-verified email is persisted. An unverified claim never
    // overwrites a stored value.
    if (identity.emailVerified && identity.email != null) {
      if (user.email != identity.email || !user.emailVerified) {
        user.email = identity.email;
        user.emailVerified = true;
        dirty = true;
      }
    }

    if (identity.displayName != null &&
        user.displayName != identity.displayName) {
      user.displayName = identity.displayName;
      dirty = true;
    }

    final lastSeen = user.lastSeenAt;
    if (lastSeen == null || now.difference(lastSeen) >= lastSeenWriteInterval) {
      user.lastSeenAt = now;
      dirty = true;
    }

    if (dirty) {
      user.updatedAt = now;
      await AppUser.db.updateRow(
        session,
        user,
        columns: (t) => [
          t.email,
          t.emailVerified,
          t.displayName,
          t.lastSeenAt,
          t.updatedAt,
        ],
      );
    }

    // Self-heal a profile with no valid role. The default student role is the
    // least-privileged role, so this cannot elevate access.
    var roleCodes = await roles.rolesForUser(session, user.id);
    if (roleCodes.isEmpty) {
      await roles.grant(session, userId: user.id, roleCode: RoleCodes.student);
      await audit.record(
        session,
        actorUserId: user.id,
        action: 'identity.role.default_grant',
        targetType: 'app_user',
        targetId: user.id.toString(),
        metadata: {'role': RoleCodes.student},
      );
      roleCodes = {RoleCodes.student};
    }

    return ProfileSnapshot(
      user: user,
      roles: roleCodes,
      permissions: RolePermissions.forRoles(roleCodes),
      created: false,
    );
  }

  Future<ProfileSnapshot> _createProfile(
    Session session,
    VerifiedIdentity identity,
  ) async {
    final now = _clock().toUtc();
    final user = AppUser(
      xyberSubject: identity.subject,
      email: identity.emailVerified ? identity.email : null,
      emailVerified: identity.emailVerified && identity.email != null,
      displayName: identity.displayName,
      status: AppUserStatus.active,
      createdAt: now,
      updatedAt: now,
      lastSeenAt: now,
    );

    try {
      await AppUser.db.insertRow(session, user);
    } on DatabaseUniqueViolationException {
      // Another request created the same subject concurrently. Reuse it.
      final raced = await AppUser.db.findFirstRow(
        session,
        where: (t) => t.xyberSubject.equals(identity.subject),
      );
      if (raced == null) rethrow;
      return _refreshExisting(session, raced, identity);
    }

    await audit.record(
      session,
      actorUserId: user.id,
      action: 'identity.profile.create',
      targetType: 'app_user',
      targetId: user.id.toString(),
    );

    try {
      await roles.grant(
        session,
        userId: user.id,
        roleCode: RoleCodes.student,
      );
    } on Object catch (error, stackTrace) {
      session.log(
        'Failed to grant the default student role to ${user.id}.',
        level: LogLevel.error,
        exception: error,
        stackTrace: stackTrace,
      );
    }

    await audit.record(
      session,
      actorUserId: user.id,
      action: 'identity.role.default_grant',
      targetType: 'app_user',
      targetId: user.id.toString(),
      metadata: {'role': RoleCodes.student},
    );

    final roleCodes = await roles.rolesForUser(session, user.id);
    return ProfileSnapshot(
      user: user,
      roles: roleCodes,
      permissions: RolePermissions.forRoles(roleCodes),
      created: true,
    );
  }
}
