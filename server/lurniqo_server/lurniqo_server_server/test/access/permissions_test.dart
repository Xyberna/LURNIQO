import 'package:lurniqo_server_server/src/access/permissions.dart';
import 'package:test/test.dart';

void main() {
  group('RolePermissions', () {
    test('every built-in role has a permission mapping', () {
      expect(RolePermissions.mappedRoles, containsAll(RoleCodes.all));
      expect(RolePermissions.mappedRoles.length, RoleCodes.all.length);
    });

    test('every mapped permission is in the known catalogue', () {
      for (final role in RoleCodes.all) {
        expect(
          RolePermissions.forRole(role).difference(Permissions.all),
          isEmpty,
          reason: '$role must not grant unknown permissions',
        );
      }
    });

    test('unknown roles grant nothing', () {
      expect(RolePermissions.forRole('made_up_role'), isEmpty);
    });

    test('student has catalogue and learning access but no admin access', () {
      final student = RolePermissions.forRole(RoleCodes.student);
      expect(student, contains(Permissions.catalogueRead));
      expect(student, contains(Permissions.learningReadOwn));
      expect(student, isNot(contains(Permissions.userRoleAssign)));
      expect(student, isNot(contains(Permissions.ledgerRead)));
      expect(student, isNot(contains(Permissions.adminDashboard)));
    });

    test('seller includes student and contributor capabilities', () {
      final seller = RolePermissions.forRole(RoleCodes.seller);
      final student = RolePermissions.forRole(RoleCodes.student);
      final contributor = RolePermissions.forRole(RoleCodes.contributor);

      expect(seller, containsAll(student));
      expect(seller, containsAll(contributor));
      expect(seller, contains(Permissions.sellerReadOwn));
      expect(seller, isNot(contains(Permissions.resourceReview)));
    });

    test('reviewer can review but cannot publish', () {
      final reviewer = RolePermissions.forRole(RoleCodes.reviewer);
      expect(reviewer, contains(Permissions.resourceReview));
      expect(reviewer, contains(Permissions.resourceRequestChanges));
      expect(reviewer, isNot(contains(Permissions.resourcePublish)));
      expect(reviewer, isNot(contains(Permissions.moderationDecide)));
    });

    test('moderator can publish and moderate', () {
      final moderator = RolePermissions.forRole(RoleCodes.moderator);
      expect(moderator, contains(Permissions.resourcePublish));
      expect(moderator, contains(Permissions.moderationDecide));
      expect(moderator, isNot(contains(Permissions.userRoleAssign)));
    });

    test('admin can assign roles but super admin holds every permission', () {
      final admin = RolePermissions.forRole(RoleCodes.admin);
      expect(admin, contains(Permissions.userRoleAssign));
      expect(admin, contains(Permissions.adminDashboard));
      expect(admin, contains(Permissions.catalogueRead));

      expect(RolePermissions.forRole(RoleCodes.superAdmin), Permissions.all);
    });

    test('role unions are merged and immutable', () {
      final merged = RolePermissions.forRoles([
        RoleCodes.student,
        RoleCodes.reviewer,
      ]);
      expect(merged, contains(Permissions.catalogueRead));
      expect(merged, contains(Permissions.resourceReview));
      expect(
        () => merged.add('some.new.permission'),
        throwsUnsupportedError,
      );
    });
  });
}
