import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'permissions.dart';

/// Reads and seeds the local role catalogue.
///
/// The catalogue of role *codes* is versioned in source. Database rows only
/// carry display metadata and the foreign key target for assignments, so a
/// stale database row can never invent a role the server does not understand.
class RoleService {
  const RoleService();

  /// Inserts any role codes missing from the database.
  ///
  /// Safe to call repeatedly and safe under concurrent login races: conflicting
  /// codes are ignored by the database. It never updates an existing row.
  Future<void> ensureCatalogue(Session session) async {
    final existing = await AppRole.db.find(
      session,
      where: (t) => t.code.inSet(RoleCodes.all),
      orderBy: (t) => t.code,
    );
    final known = {for (final role in existing) role.code};
    final missing = RoleCodes.all.difference(known);
    if (missing.isEmpty) return;

    final now = DateTime.now().toUtc();
    final rows = [
      for (final code in missing)
        AppRole(
          code: code,
          name: RoleCodes.displayNames[code] ?? code,
          description: 'Built-in LURNIQO ${code.replaceAll('_', ' ')} role.',
          createdAt: now,
        ),
    ];

    await AppRole.db.insert(
      session,
      rows,
      ignoreConflicts: true,
      noReturn: true,
    );
  }

  Future<AppRole?> findByCode(Session session, String code) {
    return AppRole.db.findFirstRow(session, where: (t) => t.code.equals(code));
  }

  /// Returns the role codes assigned to a local user.
  ///
  /// Codes that are not part of the current source catalogue are ignored so a
  /// manually corrupted row cannot expand permissions.
  Future<Set<String>> rolesForUser(Session session, UuidValue userId) async {
    final assignments = await AppUserRole.db.find(
      session,
      where: (t) => t.userId.equals(userId),
    );
    if (assignments.isEmpty) return const {};

    final roleIds = {for (final assignment in assignments) assignment.roleId};
    final roles = await AppRole.db.find(
      session,
      where: (t) => t.id.inSet(roleIds),
    );
    return {
      for (final role in roles)
        if (RoleCodes.all.contains(role.code)) role.code,
    };
  }

  /// Grants a role if it is not already assigned. Returns true when a new
  /// assignment was inserted.
  Future<bool> grant(
    Session session, {
    required UuidValue userId,
    required String roleCode,
    UuidValue? grantedBy,
  }) async {
    if (!RoleCodes.all.contains(roleCode)) {
      throw ArgumentError.value(roleCode, 'roleCode', 'Unknown role code.');
    }

    await ensureCatalogue(session);
    final role = await findByCode(session, roleCode);
    if (role == null) {
      throw StateError('Role "$roleCode" is missing from the catalogue.');
    }

    final existing = await AppUserRole.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId) & t.roleId.equals(role.id),
    );
    if (existing != null) return false;

    await AppUserRole.db.insertRow(
      session,
      AppUserRole(
        userId: userId,
        roleId: role.id,
        grantedAt: DateTime.now().toUtc(),
        grantedBy: grantedBy,
      ),
    );
    return true;
  }
}
