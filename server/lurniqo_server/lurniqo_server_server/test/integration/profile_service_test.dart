import 'package:lurniqo_server_server/src/access/permissions.dart';
import 'package:lurniqo_server_server/src/access/principal.dart';
import 'package:lurniqo_server_server/src/access/role_service.dart';
import 'package:lurniqo_server_server/src/generated/protocol.dart';
import 'package:lurniqo_server_server/src/identity/authentication_handler.dart';
import 'package:lurniqo_server_server/src/identity/identity_models.dart';
import 'package:lurniqo_server_server/src/users/profile_service.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

class _StaticVerifier implements IdentityVerifier {
  _StaticVerifier(this.result);

  final Object result;
  int calls = 0;

  @override
  Future<VerifiedIdentity> verify(String token) async {
    calls++;
    final value = result;
    if (value is VerifiedIdentity) return value;
    throw value;
  }
}

VerifiedIdentity _identity({
  String subject = 'subject-1',
  String? email = 'learner@example.test',
  bool emailVerified = true,
  String? displayName = 'Test Learner',
}) {
  return VerifiedIdentity(
    subject: subject,
    issuer: 'https://identity.test',
    audience: 'lurniqo-server',
    expiresAt: DateTime.utc(2026, 12, 7, 11),
    issuedAt: DateTime.utc(2026, 12, 7, 9),
    displayName: displayName,
    email: email,
    emailVerified: emailVerified,
    tokenId: 'token-1',
  );
}

void main() {
  final clock = DateTime.utc(2026, 12, 7, 10);

  withServerpod('Given ProfileService', (sessionBuilder, endpoints) {
    late ProfileService profiles;

    setUp(() {
      profiles = ProfileService(clock: () => clock);
    });

    test(
      'creates a profile with the default student role and audit trail',
      () async {
        final session = sessionBuilder.build();

        final snapshot = await profiles.ensureProfile(session, _identity());

        expect(snapshot.created, isTrue);
        expect(snapshot.user.xyberSubject, 'subject-1');
        expect(snapshot.user.email, 'learner@example.test');
        expect(snapshot.user.emailVerified, isTrue);
        expect(snapshot.user.displayName, 'Test Learner');
        expect(snapshot.user.status, AppUserStatus.active);
        expect(snapshot.roles, {RoleCodes.student});
        expect(snapshot.permissions, contains(Permissions.catalogueRead));
        expect(
          snapshot.permissions,
          isNot(contains(Permissions.userRoleAssign)),
          reason: 'a default student must not receive administrative access',
        );

        final storedRoles = await RoleService().rolesForUser(
          session,
          snapshot.user.id,
        );
        expect(storedRoles, {RoleCodes.student});

        final audits = await AuditLog.db.find(
          session,
          where: (t) => t.targetId.equals(snapshot.user.id.toString()),
        );
        expect(
          audits.map((a) => a.action),
          containsAll([
            'identity.profile.create',
            'identity.role.default_grant',
          ]),
        );
      },
    );

    test('is idempotent for repeated logins with the same subject', () async {
      final session = sessionBuilder.build();

      final first = await profiles.ensureProfile(session, _identity());
      final second = await profiles.ensureProfile(session, _identity());

      expect(second.created, isFalse);
      expect(second.user.id, first.user.id);

      final users = await AppUser.db.find(
        session,
        where: (t) => t.xyberSubject.equals('subject-1'),
      );
      expect(users, hasLength(1));

      final assignments = await AppUserRole.db.find(
        session,
        where: (t) => t.userId.equals(first.user.id),
      );
      expect(
        assignments,
        hasLength(1),
        reason: 'the default role must not be granted twice',
      );
    });

    test('never persists an unverified email claim', () async {
      final session = sessionBuilder.build();

      final snapshot = await profiles.ensureProfile(
        session,
        _identity(email: 'unverified@example.test', emailVerified: false),
      );

      expect(snapshot.user.email, isNull);
      expect(snapshot.user.emailVerified, isFalse);
    });

    test(
      'promotes a stored email only when the provider verifies it',
      () async {
        final session = sessionBuilder.build();

        final created = await profiles.ensureProfile(
          session,
          _identity(email: 'unverified@example.test', emailVerified: false),
        );
        expect(created.user.email, isNull);

        final refreshed = await profiles.ensureProfile(
          session,
          _identity(email: 'verified@example.test', emailVerified: true),
        );
        expect(refreshed.user.id, created.user.id);
        expect(refreshed.user.email, 'verified@example.test');
        expect(refreshed.user.emailVerified, isTrue);
      },
    );

    test('rejects a disabled account and records the denial', () async {
      final session = sessionBuilder.build();
      final snapshot = await profiles.ensureProfile(session, _identity());

      snapshot.user.status = AppUserStatus.disabled;
      await AppUser.db.updateRow(session, snapshot.user);

      await expectLater(
        profiles.ensureProfile(session, _identity()),
        throwsA(
          isA<IdentityException>().having(
            (e) => e.code,
            'code',
            IdentityErrorCode.accountDisabled,
          ),
        ),
      );

      final audits = await AuditLog.db.find(
        session,
        where: (t) =>
            t.targetId.equals(snapshot.user.id.toString()) &
            t.action.equals('identity.login.denied'),
      );
      expect(audits, hasLength(1));
    });

    test(
      'loads a principal for an active user and denies a disabled user',
      () async {
        final session = sessionBuilder.build();
        final snapshot = await profiles.ensureProfile(session, _identity());

        final principal = await profiles.principalForUserId(
          session,
          snapshot.user.id,
        );
        expect(principal, isNotNull);
        expect(principal!.roles, {RoleCodes.student});
        expect(principal.hasPermission(Permissions.catalogueRead), isTrue);
        expect(principal.hasPermission(Permissions.userRoleAssign), isFalse);

        snapshot.user.status = AppUserStatus.disabled;
        await AppUser.db.updateRow(session, snapshot.user);

        expect(
          await profiles.principalForUserId(session, snapshot.user.id),
          isNull,
        );
      },
    );

    test('honours an explicitly granted role', () async {
      final session = sessionBuilder.build();
      final snapshot = await profiles.ensureProfile(session, _identity());

      await RoleService().grant(
        session,
        userId: snapshot.user.id,
        roleCode: RoleCodes.reviewer,
      );

      final principal = await profiles.principalForUserId(
        session,
        snapshot.user.id,
      );
      expect(
        principal!.roles,
        containsAll([RoleCodes.student, RoleCodes.reviewer]),
      );
      expect(principal.hasPermission(Permissions.resourceReview), isTrue);
      expect(principal.hasPermission(Permissions.resourcePublish), isFalse);
    });
  });

  withServerpod('Given XyberIdentityAuthenticationHandler', (
    sessionBuilder,
    endpoints,
  ) {
    late ProfileService profiles;

    setUp(() {
      profiles = ProfileService(clock: () => clock);
    });

    test(
      'maps a verified subject to the local user id and role scopes',
      () async {
        final verifier = _StaticVerifier(_identity());
        final handler = XyberIdentityAuthenticationHandler(
          verifier: verifier,
          profiles: profiles,
        );
        final session = sessionBuilder.build();

        final info = await handler.handle(session, 'raw-token');

        expect(verifier.calls, 1);
        expect(info, isNotNull);
        expect(info!.userIdentifier, isNot('subject-1'));

        final user = await AppUser.db.findById(
          session,
          UuidValue.withValidation(info.userIdentifier),
        );
        expect(user, isNotNull);
        expect(user!.xyberSubject, 'subject-1');

        expect(
          info.scopes.map((scope) => scope.name),
          containsAll([
            Permissions.catalogueRead,
            Permissions.learningReadOwn,
          ]),
        );
        expect(
          info.scopes.map((scope) => scope.name),
          isNot(contains(Permissions.userRoleAssign)),
        );
      },
    );

    test('returns null when token verification fails', () async {
      final verifier = _StaticVerifier(
        const IdentityException(
          IdentityErrorCode.invalidSignature,
          'bad signature',
        ),
      );
      final handler = XyberIdentityAuthenticationHandler(
        verifier: verifier,
        profiles: profiles,
      );

      expect(await handler.handle(sessionBuilder.build(), 'raw-token'), isNull);
    });

    test('returns null for a disabled local account', () async {
      final session = sessionBuilder.build();
      final snapshot = await profiles.ensureProfile(session, _identity());
      snapshot.user.status = AppUserStatus.disabled;
      await AppUser.db.updateRow(session, snapshot.user);

      final handler = XyberIdentityAuthenticationHandler(
        verifier: _StaticVerifier(_identity()),
        profiles: profiles,
      );

      expect(await handler.handle(session, 'raw-token'), isNull);
    });
  });
}
