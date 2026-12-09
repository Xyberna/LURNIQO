import 'package:lurniqo_server_server/src/access/permissions.dart';
import 'package:lurniqo_server_server/src/access/principal.dart';
import 'package:lurniqo_server_server/src/catalogue/catalogue_rules.dart';
import 'package:lurniqo_server_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// Builds a valid CBSE class 10 catalogue input. Individual tests override the
/// fields they are exercising.
CatalogueItemInput _input({
  String title = 'Algebra Foundations',
  String summary = 'A structured introduction to algebraic expressions.',
  String description =
      'Covers variables, expressions, identities and worked practice '
      'questions for class 10.',
  String board = 'CBSE',
  String qualification = 'secondary',
  int classLevel = 10,
  String? stream,
  String subject = 'Mathematics',
  String? academicYear = '2025-26',
  String? syllabusVersion = '2025-26',
  String? chapter = 'Polynomials',
  String? topic = 'Identities',
  String resourceType = 'notes',
  String language = 'English',
  int pricePaise = 49900,
  String currency = 'INR',
}) {
  return CatalogueItemInput(
    title: title,
    summary: summary,
    description: description,
    board: board,
    qualification: qualification,
    classLevel: classLevel,
    stream: stream,
    subject: subject,
    academicYear: academicYear,
    syllabusVersion: syllabusVersion,
    chapter: chapter,
    topic: topic,
    resourceType: resourceType,
    language: language,
    pricePaise: pricePaise,
    currency: currency,
  );
}

void main() {
  final now = DateTime.utc(2026, 12, 7, 10);

  withServerpod('Given Catalogue', (sessionBuilder, endpoints) {
    Future<AppUser> createUser(Session session, String subject) async {
      final user = AppUser(
        xyberSubject: subject,
        emailVerified: false,
        status: AppUserStatus.active,
        createdAt: now,
        updatedAt: now,
      );
      await AppUser.db.insertRow(session, user);
      return user;
    }

    Set<Scope> scopesFor(List<String> roles) {
      return RolePermissions.forRoles(
        roles,
      ).map((permission) => Scope(permission)).toSet();
    }

    TestSessionBuilder asUser(AppUser user, List<String> roles) {
      return sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          user.id.toString(),
          scopesFor(roles),
        ),
      );
    }

    Future<CatalogueItem> createDraft(
      Session session,
      AppUser owner, {
      CatalogueItemInput? input,
    }) async {
      return endpoints.sellerCatalogue.createDraft(
        asUser(owner, [RoleCodes.seller]),
        input ?? _input(),
      );
    }

    Future<CatalogueItem> publishedItem(
      Session session,
      AppUser owner, {
      CatalogueItemInput? input,
      AppUser? moderator,
    }) async {
      final draft = await createDraft(session, owner, input: input);
      final reviewer = moderator ?? owner;
      final reviewerRoles = moderator == null
          ? [RoleCodes.seller, RoleCodes.moderator]
          : [RoleCodes.moderator];
      await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
      );
      return endpoints.reviewCatalogue.publish(
        asUser(reviewer, reviewerRoles),
        draft.id,
      );
    }

    test('exposes the versioned taxonomy', () async {
      final taxonomy = await endpoints.catalogue.taxonomy(sessionBuilder);

      expect(taxonomy.boards, containsAll(['CBSE', 'ICSE', 'ISC']));
      expect(taxonomy.classLevels, List.generate(12, (i) => i + 1));
      expect(taxonomy.qualifications, contains('senior_secondary'));
      expect(taxonomy.streams, containsAll(['Science', 'Commerce']));
      expect(
        taxonomy.resourceTypes,
        containsAll(['notes', 'previous_year_papers', 'mock_tests']),
      );
      expect(taxonomy.statuses, contains('published'));
      expect(taxonomy.sortOptions, contains('price_asc'));
    });

    test('creates a draft with a version snapshot and audit record', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-create');

      final item = await createDraft(session, owner);

      expect(item.status, CatalogueStatus.draft);
      expect(item.version, 1);
      expect(item.ownerUserId, owner.id);
      expect(item.pricePaise, 49900);
      expect(item.currency, 'INR');

      final versions = await CatalogueItemVersion.db.find(
        session,
        where: (t) => t.itemId.equals(item.id),
      );
      expect(versions, hasLength(1));
      expect(versions.single.version, 1);
      expect(versions.single.title, 'Algebra Foundations');

      final audits = await AuditLog.db.find(
        session,
        where: (t) =>
            t.targetId.equals(item.id.toString()) &
            t.action.equals('catalogue.item.create'),
      );
      expect(audits, hasLength(1));
      expect(audits.single.actorUserId, owner.id);
    });

    test('rejects incompatible board, class and stream combinations', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-taxonomy');

      await expectLater(
        createDraft(
          session,
          owner,
          input: _input(board: 'ISC', classLevel: 10),
        ),
        throwsA(
          isA<CatalogueException>()
              .having((e) => e.code, 'code', 'catalogue.incompatible_taxonomy')
              .having((e) => e.field, 'field', 'classLevel'),
        ),
      );

      await expectLater(
        createDraft(
          session,
          owner,
          input: _input(
            qualification: 'senior_secondary',
            classLevel: 11,
            stream: null,
          ),
        ),
        throwsA(
          isA<CatalogueException>()
              .having((e) => e.code, 'code', 'catalogue.invalid_field')
              .having((e) => e.field, 'field', 'stream'),
        ),
      );

      await expectLater(
        createDraft(session, owner, input: _input(currency: 'USD')),
        throwsA(
          isA<CatalogueException>().having(
            (e) => e.code,
            'code',
            'catalogue.unsupported_currency',
          ),
        ),
      );

      // Valid senior-secondary combination still works.
      final ok = await createDraft(
        session,
        owner,
        input: _input(
          board: 'CBSE',
          qualification: 'senior_secondary',
          classLevel: 11,
          stream: 'Science',
          subject: 'Physics',
        ),
      );
      expect(ok.stream, 'Science');
    });

    test('hides drafts from public listing and detail', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-visibility');

      final draft = await createDraft(session, owner);

      final page = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(),
      );
      expect(page.total, 0);
      expect(page.items, isEmpty);
      expect(await endpoints.catalogue.get(sessionBuilder, draft.id), isNull);

      await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
      );
      // Submitted but unpublished is still hidden.
      expect(
        (await endpoints.catalogue.list(
          sessionBuilder,
          CatalogueQuery(),
        )).total,
        0,
      );

      await endpoints.reviewCatalogue.publish(
        asUser(owner, [RoleCodes.seller, RoleCodes.moderator]),
        draft.id,
      );

      final publicPage = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(),
      );
      expect(publicPage.total, 1);
      expect(publicPage.items.single.id, draft.id);
      expect(
        await endpoints.catalogue.get(sessionBuilder, draft.id),
        isNotNull,
      );
    });

    test('runs draft, submit, publish and unpublish lifecycle', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-lifecycle');
      final moderator = await createUser(session, 'moderator-lifecycle');

      final draft = await createDraft(session, owner);
      final submitted = await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
      );
      expect(submitted.status, CatalogueStatus.submitted);
      expect(submitted.submittedAt, isNotNull);

      final queue = await endpoints.reviewCatalogue.queue(
        asUser(moderator, [RoleCodes.moderator]),
      );
      expect(queue.items.map((i) => i.id), contains(draft.id));

      final published = await endpoints.reviewCatalogue.publish(
        asUser(moderator, [RoleCodes.moderator]),
        draft.id,
      );
      expect(published.status, CatalogueStatus.published);
      expect(published.publishedAt, isNotNull);
      expect(published.reviewedBy, moderator.id);

      final unpublished = await endpoints.reviewCatalogue.unpublish(
        asUser(moderator, [RoleCodes.moderator]),
        draft.id,
        'Licence declaration needs revision.',
      );
      expect(unpublished.status, CatalogueStatus.unpublished);
      expect(unpublished.reviewNote, contains('Licence'));

      final audits = await AuditLog.db.find(
        session,
        where: (t) => t.targetId.equals(draft.id.toString()),
      );
      expect(
        audits.map((a) => a.action),
        containsAll([
          'catalogue.item.create',
          'catalogue.item.submit',
          'catalogue.item.publish',
          'catalogue.item.unpublish',
        ]),
      );
    });

    test('supports request-changes, owner edit and resubmission', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-changes');
      final reviewer = await createUser(session, 'reviewer-changes');

      final draft = await createDraft(session, owner);
      await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
      );

      final changed = await endpoints.reviewCatalogue.requestChanges(
        asUser(reviewer, [RoleCodes.reviewer]),
        draft.id,
        'Add a worked example for each identity.',
      );
      expect(changed.status, CatalogueStatus.changesRequested);
      expect(changed.reviewNote, contains('worked example'));

      final edited = await endpoints.sellerCatalogue.updateDraft(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
        _input(title: 'Algebra Foundations, Revised'),
      );
      expect(edited.version, 2);
      expect(edited.title, 'Algebra Foundations, Revised');
      expect(edited.status, CatalogueStatus.changesRequested);

      final versions = await CatalogueItemVersion.db.find(
        session,
        where: (t) => t.itemId.equals(draft.id),
        orderBy: (t) => t.version,
      );
      expect(versions.map((v) => v.version), [1, 2]);

      final resubmitted = await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
      );
      expect(resubmitted.status, CatalogueStatus.submitted);
      expect(resubmitted.reviewNote, isNull);
    });

    test('rejects a submission with a reviewer reason', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-reject');
      final moderator = await createUser(session, 'moderator-reject');

      final draft = await createDraft(session, owner);
      await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        draft.id,
      );

      final rejected = await endpoints.reviewCatalogue.reject(
        asUser(moderator, [RoleCodes.moderator]),
        draft.id,
        'Copyright declaration is incomplete.',
      );
      expect(rejected.status, CatalogueStatus.rejected);
      expect(rejected.reviewNote, contains('Copyright'));
    });

    test(
      'prevents an owner from reading or editing another owner draft',
      () async {
        final session = sessionBuilder.build();
        final ownerA = await createUser(session, 'seller-a');
        final ownerB = await createUser(session, 'seller-b');

        final draft = await createDraft(session, ownerA);

        final listing = await endpoints.sellerCatalogue.myItems(
          asUser(ownerB, [RoleCodes.seller]),
        );
        expect(listing.items.map((i) => i.id), isNot(contains(draft.id)));

        await expectLater(
          endpoints.sellerCatalogue.updateDraft(
            asUser(ownerB, [RoleCodes.seller]),
            draft.id,
            _input(title: 'Hijacked title'),
          ),
          throwsA(
            isA<CatalogueException>().having(
              (e) => e.code,
              'code',
              'catalogue.not_found',
            ),
          ),
        );

        await expectLater(
          endpoints.sellerCatalogue.submit(
            asUser(ownerB, [RoleCodes.seller]),
            draft.id,
          ),
          throwsA(
            isA<CatalogueException>().having(
              (e) => e.code,
              'code',
              'catalogue.not_found',
            ),
          ),
        );
      },
    );

    test('fails closed for unauthenticated and unprivileged calls', () async {
      final session = sessionBuilder.build();
      final seller = await createUser(session, 'seller-auth');

      await expectLater(
        endpoints.sellerCatalogue.createDraft(sessionBuilder, _input()),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );

      await expectLater(
        endpoints.sellerCatalogue.myItems(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );

      // A seller can author but cannot use reviewer decisions.
      await expectLater(
        endpoints.reviewCatalogue.queue(
          asUser(seller, [RoleCodes.seller]),
        ),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );

      final draft = await createDraft(session, seller);
      await endpoints.sellerCatalogue.submit(
        asUser(seller, [RoleCodes.seller]),
        draft.id,
      );
      await expectLater(
        endpoints.reviewCatalogue.publish(
          asUser(seller, [RoleCodes.seller]),
          draft.id,
        ),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('escapes wildcard characters in search terms', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-search');

      await publishedItem(
        session,
        owner,
        input: _input(title: 'Algebra Basics'),
        moderator: owner,
      );
      await publishedItem(
        session,
        owner,
        input: _input(title: '100% Marks Guide', chapter: 'Percentages'),
        moderator: owner,
      );
      await publishedItem(
        session,
        owner,
        input: _input(title: 'Chapter_Notes', chapter: 'Revision'),
        moderator: owner,
      );

      final all = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(),
      );
      expect(all.total, 3);

      final percent = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(search: '%'),
      );
      expect(percent.total, 1);
      expect(percent.items.single.title, '100% Marks Guide');

      final underscore = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(search: '_'),
      );
      expect(underscore.total, 1);
      expect(underscore.items.single.title, 'Chapter_Notes');
    });

    test('paginates published results without unbounded pages', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-page');

      for (var i = 0; i < 3; i++) {
        await publishedItem(
          session,
          owner,
          input: _input(title: 'Paginated Resource $i'),
          moderator: owner,
        );
      }

      final first = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(limit: 2),
      );
      expect(first.total, 3);
      expect(first.items, hasLength(2));
      expect(first.limit, 2);
      expect(first.offset, 0);
      expect(first.hasMore, isTrue);

      final second = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(limit: 2, offset: 2),
      );
      expect(second.items, hasLength(1));
      expect(second.hasMore, isFalse);

      final clamped = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(limit: 9999),
      );
      expect(clamped.limit, CatalogueRules.maxLimit);
    });

    test('filters published items by taxonomy', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-filter');

      await publishedItem(
        session,
        owner,
        input: _input(title: 'CBSE Maths', board: 'CBSE', classLevel: 10),
        moderator: owner,
      );
      await publishedItem(
        session,
        owner,
        input: _input(
          title: 'ICSE Maths',
          board: 'ICSE',
          qualification: 'secondary',
          classLevel: 10,
        ),
        moderator: owner,
      );
      await publishedItem(
        session,
        owner,
        input: _input(
          title: 'ISC Physics',
          board: 'ISC',
          qualification: 'senior_secondary',
          classLevel: 11,
          stream: 'Science',
          subject: 'Physics',
        ),
        moderator: owner,
      );

      final cbse = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(board: 'cbse'),
      );
      expect(cbse.total, 1);
      expect(cbse.items.single.title, 'CBSE Maths');

      final senior = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(
          qualification: 'senior_secondary',
          stream: 'Science',
        ),
      );
      expect(senior.total, 1);
      expect(senior.items.single.title, 'ISC Physics');

      final unknownBoard = await endpoints.catalogue.list(
        sessionBuilder,
        CatalogueQuery(board: 'NotARealBoard'),
      );
      expect(unknownBoard.total, 0);
    });

    test('owner listing exposes drafts and honours status filters', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-list');

      final draft = await createDraft(
        session,
        owner,
        input: _input(title: 'Draft One'),
      );
      final submitted = await createDraft(
        session,
        owner,
        input: _input(title: 'Draft Two'),
      );
      await endpoints.sellerCatalogue.submit(
        asUser(owner, [RoleCodes.seller]),
        submitted.id,
      );

      final all = await endpoints.sellerCatalogue.myItems(
        asUser(owner, [RoleCodes.seller]),
      );
      expect(all.total, 2);
      expect(all.items.map((i) => i.id), containsAll([draft.id, submitted.id]));

      final drafts = await endpoints.sellerCatalogue.myItems(
        asUser(owner, [RoleCodes.seller]),
        status: CatalogueStatus.draft,
      );
      expect(drafts.total, 1);
      expect(drafts.items.single.id, draft.id);

      await expectLater(
        endpoints.sellerCatalogue.myItems(
          asUser(owner, [RoleCodes.seller]),
          status: 'not-a-status',
        ),
        throwsA(
          isA<CatalogueException>().having(
            (e) => e.code,
            'code',
            'catalogue.invalid_field',
          ),
        ),
      );
    });

    test('returns not found for missing catalogue ids', () async {
      final session = sessionBuilder.build();
      final owner = await createUser(session, 'seller-missing');

      expect(
        await endpoints.catalogue.get(
          sessionBuilder,
          UuidValue.withValidation(const Uuid().v7()),
        ),
        isNull,
      );

      final missing = UuidValue.withValidation(const Uuid().v7());
      await expectLater(
        endpoints.sellerCatalogue.submit(
          asUser(owner, [RoleCodes.seller]),
          missing,
        ),
        throwsA(
          isA<CatalogueException>().having(
            (e) => e.code,
            'code',
            'catalogue.not_found',
          ),
        ),
      );
    });
  });
}
