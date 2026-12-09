import 'package:serverpod/serverpod.dart';

import '../audit/audit_service.dart';
import '../generated/protocol.dart';
import 'catalogue_rules.dart';

/// Owner and reviewer workflows for educational catalogue items.
///
/// The public read path never trusts client filters to widen access. Owner
/// operations always prove ownership with the authenticated local user id.
/// Reviewer operations are authorised by the endpoint from the permission
/// scopes on the verified session, not from anything in the request body.
class CatalogueService {
  CatalogueService({
    this.audit = const AuditService(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AuditService audit;
  final DateTime Function() _clock;

  /// Public, published-only search with filters and pagination.
  Future<CataloguePage> listPublished(
    Session session,
    CatalogueQuery query,
  ) {
    return _list(
      session,
      query: query,
      fixedStatus: CatalogueStatus.published,
      orderByPublished: true,
    );
  }

  /// Public detail view. Unpublished records are indistinguishable from
  /// missing records to an anonymous caller.
  Future<CatalogueItem?> getPublished(Session session, UuidValue id) async {
    final item = await CatalogueItem.db.findById(session, id);
    if (item == null || item.status != CatalogueStatus.published) return null;
    return item;
  }

  /// The caller's own items, including drafts and review outcomes.
  Future<CataloguePage> listForOwner(
    Session session, {
    required UuidValue ownerUserId,
    String? status,
    int? limit,
    int? offset,
  }) {
    return _list(
      session,
      query: CatalogueQuery(limit: limit, offset: offset),
      ownerUserId: ownerUserId,
      fixedStatus: _normalizeStatusFilter(status),
      orderByPublished: false,
    );
  }

  Future<CatalogueItem> createDraft(
    Session session, {
    required UuidValue ownerUserId,
    required CatalogueItemInput input,
  }) async {
    final normalized = CatalogueRules.normalize(input);
    final now = _clock().toUtc();
    final item = CatalogueItem(
      ownerUserId: ownerUserId,
      title: normalized.title,
      summary: normalized.summary,
      description: normalized.description,
      board: normalized.board,
      qualification: normalized.qualification,
      classLevel: normalized.classLevel,
      stream: normalized.stream,
      subject: normalized.subject,
      academicYear: normalized.academicYear,
      syllabusVersion: normalized.syllabusVersion,
      chapter: normalized.chapter,
      topic: normalized.topic,
      resourceType: normalized.resourceType,
      language: normalized.language,
      status: CatalogueStatus.draft,
      pricePaise: normalized.pricePaise,
      currency: normalized.currency,
      version: 1,
      createdAt: now,
      updatedAt: now,
    );

    await CatalogueItem.db.insertRow(session, item);
    await _snapshot(session, item, createdBy: ownerUserId);
    await audit.record(
      session,
      actorUserId: ownerUserId,
      action: 'catalogue.item.create',
      targetType: 'catalogue_item',
      targetId: item.id.toString(),
      metadata: {'version': item.version, 'status': item.status},
    );
    return item;
  }

  Future<CatalogueItem> updateDraft(
    Session session, {
    required UuidValue ownerUserId,
    required UuidValue itemId,
    required CatalogueItemInput input,
  }) async {
    final item = await _loadOwned(session, ownerUserId, itemId);
    if (!CatalogueStatus.isOwnerEditable(item.status)) {
      throw CatalogueException(
        code: 'catalogue.invalid_transition',
        message:
            'Only drafts, rejected items and items with requested changes '
            'can be edited.',
        field: 'status',
      );
    }

    final normalized = CatalogueRules.normalize(input);
    final now = _clock().toUtc();
    item
      ..title = normalized.title
      ..summary = normalized.summary
      ..description = normalized.description
      ..board = normalized.board
      ..qualification = normalized.qualification
      ..classLevel = normalized.classLevel
      ..stream = normalized.stream
      ..subject = normalized.subject
      ..academicYear = normalized.academicYear
      ..syllabusVersion = normalized.syllabusVersion
      ..chapter = normalized.chapter
      ..topic = normalized.topic
      ..resourceType = normalized.resourceType
      ..language = normalized.language
      ..pricePaise = normalized.pricePaise
      ..currency = normalized.currency
      ..version = item.version + 1
      ..updatedAt = now;

    await CatalogueItem.db.updateRow(
      session,
      item,
      columns: (t) => [
        t.title,
        t.summary,
        t.description,
        t.board,
        t.qualification,
        t.classLevel,
        t.stream,
        t.subject,
        t.academicYear,
        t.syllabusVersion,
        t.chapter,
        t.topic,
        t.resourceType,
        t.language,
        t.pricePaise,
        t.currency,
        t.version,
        t.updatedAt,
      ],
    );
    await _snapshot(session, item, createdBy: ownerUserId);
    await audit.record(
      session,
      actorUserId: ownerUserId,
      action: 'catalogue.item.update',
      targetType: 'catalogue_item',
      targetId: item.id.toString(),
      metadata: {'version': item.version},
    );
    return item;
  }

  Future<CatalogueItem> submit(
    Session session, {
    required UuidValue ownerUserId,
    required UuidValue itemId,
  }) async {
    final item = await _loadOwned(session, ownerUserId, itemId);
    const allowed = {
      CatalogueStatus.draft,
      CatalogueStatus.changesRequested,
      CatalogueStatus.rejected,
      CatalogueStatus.unpublished,
    };
    if (!allowed.contains(item.status)) {
      throw CatalogueException(
        code: 'catalogue.invalid_transition',
        message: 'This item cannot be submitted from its current status.',
        field: 'status',
      );
    }

    final now = _clock().toUtc();
    item
      ..status = CatalogueStatus.submitted
      ..submittedAt = now
      ..reviewNote = null
      ..reviewedAt = null
      ..reviewedBy = null
      ..updatedAt = now;
    await CatalogueItem.db.updateRow(
      session,
      item,
      columns: (t) => [
        t.status,
        t.submittedAt,
        t.reviewNote,
        t.reviewedAt,
        t.reviewedBy,
        t.updatedAt,
      ],
    );
    await audit.record(
      session,
      actorUserId: ownerUserId,
      action: 'catalogue.item.submit',
      targetType: 'catalogue_item',
      targetId: item.id.toString(),
      metadata: {'version': item.version},
    );
    return item;
  }

  Future<CatalogueItem> withdraw(
    Session session, {
    required UuidValue ownerUserId,
    required UuidValue itemId,
  }) async {
    final item = await _loadOwned(session, ownerUserId, itemId);
    if (item.status != CatalogueStatus.submitted) {
      throw CatalogueException(
        code: 'catalogue.invalid_transition',
        message: 'Only submitted items can be withdrawn.',
        field: 'status',
      );
    }

    final now = _clock().toUtc();
    item
      ..status = CatalogueStatus.draft
      ..submittedAt = null
      ..updatedAt = now;
    await CatalogueItem.db.updateRow(
      session,
      item,
      columns: (t) => [t.status, t.submittedAt, t.updatedAt],
    );
    await audit.record(
      session,
      actorUserId: ownerUserId,
      action: 'catalogue.item.withdraw',
      targetType: 'catalogue_item',
      targetId: item.id.toString(),
    );
    return item;
  }

  /// Reviewers see only submitted items, oldest first.
  Future<CataloguePage> reviewQueue(
    Session session, {
    int? limit,
    int? offset,
  }) async {
    final pageLimit = CatalogueRules.normalizeLimit(limit);
    final pageOffset = CatalogueRules.normalizeOffset(offset);
    final total = await CatalogueItem.db.count(
      session,
      where: (t) => t.status.equals(CatalogueStatus.submitted),
    );
    final items = await CatalogueItem.db.find(
      session,
      where: (t) => t.status.equals(CatalogueStatus.submitted),
      orderBy: (t) => t.submittedAt,
      limit: pageLimit,
      offset: pageOffset,
    );
    return CataloguePage(
      items: items,
      total: total,
      limit: pageLimit,
      offset: pageOffset,
      hasMore: pageOffset + items.length < total,
    );
  }

  Future<CatalogueItem> publish(
    Session session, {
    required UuidValue reviewerUserId,
    required UuidValue itemId,
  }) async {
    final item = await _loadReviewable(session, itemId);
    return _decide(
      session,
      item: item,
      reviewerUserId: reviewerUserId,
      action: 'catalogue.item.publish',
      status: CatalogueStatus.published,
      note: null,
      setPublishedAt: true,
    );
  }

  Future<CatalogueItem> requestChanges(
    Session session, {
    required UuidValue reviewerUserId,
    required UuidValue itemId,
    required String reason,
  }) async {
    final item = await _loadReviewable(session, itemId);
    return _decide(
      session,
      item: item,
      reviewerUserId: reviewerUserId,
      action: 'catalogue.item.request_changes',
      status: CatalogueStatus.changesRequested,
      note: _reason(reason),
      setPublishedAt: false,
    );
  }

  Future<CatalogueItem> reject(
    Session session, {
    required UuidValue reviewerUserId,
    required UuidValue itemId,
    required String reason,
  }) async {
    final item = await _loadReviewable(session, itemId);
    return _decide(
      session,
      item: item,
      reviewerUserId: reviewerUserId,
      action: 'catalogue.item.reject',
      status: CatalogueStatus.rejected,
      note: _reason(reason),
      setPublishedAt: false,
    );
  }

  Future<CatalogueItem> unpublish(
    Session session, {
    required UuidValue reviewerUserId,
    required UuidValue itemId,
    String? reason,
  }) async {
    final item = await CatalogueItem.db.findById(session, itemId);
    if (item == null) {
      throw CatalogueException(
        code: 'catalogue.not_found',
        message: 'Catalogue item not found.',
      );
    }
    if (item.status != CatalogueStatus.published) {
      throw CatalogueException(
        code: 'catalogue.invalid_transition',
        message: 'Only published items can be unpublished.',
        field: 'status',
      );
    }

    final now = _clock().toUtc();
    item
      ..status = CatalogueStatus.unpublished
      ..reviewNote = reason == null ? null : _reason(reason)
      ..reviewedAt = now
      ..reviewedBy = reviewerUserId
      ..updatedAt = now;
    await CatalogueItem.db.updateRow(
      session,
      item,
      columns: (t) => [
        t.status,
        t.reviewNote,
        t.reviewedAt,
        t.reviewedBy,
        t.updatedAt,
      ],
    );
    await audit.record(
      session,
      actorUserId: reviewerUserId,
      action: 'catalogue.item.unpublish',
      targetType: 'catalogue_item',
      targetId: item.id.toString(),
    );
    return item;
  }

  Future<CataloguePage> _list(
    Session session, {
    required CatalogueQuery query,
    UuidValue? ownerUserId,
    String? fixedStatus,
    required bool orderByPublished,
  }) async {
    final limit = CatalogueRules.normalizeLimit(query.limit);
    final offset = CatalogueRules.normalizeOffset(query.offset);
    final sort = CatalogueRules.normalizeSort(query.sort);
    final search = CatalogueRules.normalizeFilter(query.search);
    final board = CatalogueRules.canonicalFilter(
      query.board,
      CatalogueRules.boards,
    );
    final qualification = CatalogueRules.canonicalFilter(
      query.qualification,
      CatalogueRules.qualifications,
    );
    final subject = CatalogueRules.canonicalFilter(
      query.subject,
      CatalogueRules.subjects,
    );
    final stream = CatalogueRules.canonicalFilter(
      query.stream,
      CatalogueRules.streams,
    );
    final resourceType = CatalogueRules.canonicalFilter(
      query.resourceType,
      CatalogueRules.resourceTypes,
    );
    final language = CatalogueRules.canonicalFilter(
      query.language,
      CatalogueRules.languages,
    );
    final pattern = search == null ? null : _searchPattern(search);

    Expression buildFilter(CatalogueItemTable t) {
      Expression expression;
      if (fixedStatus != null) {
        expression = t.status.equals(fixedStatus);
      } else if (ownerUserId != null) {
        expression = t.ownerUserId.equals(ownerUserId);
      } else {
        throw ArgumentError(
          'A catalogue listing requires a status or an owner.',
        );
      }
      if (ownerUserId != null && fixedStatus != null) {
        expression = expression & t.ownerUserId.equals(ownerUserId);
      }
      if (board != null) expression = expression & t.board.equals(board);
      if (qualification != null) {
        expression = expression & t.qualification.equals(qualification);
      }
      if (query.classLevel != null) {
        expression = expression & t.classLevel.equals(query.classLevel!);
      }
      if (subject != null) expression = expression & t.subject.equals(subject);
      if (stream != null) expression = expression & t.stream.equals(stream);
      if (resourceType != null) {
        expression = expression & t.resourceType.equals(resourceType);
      }
      if (language != null) {
        expression = expression & t.language.equals(language);
      }
      if (pattern != null) {
        expression =
            expression &
            (t.title.ilike(pattern) |
                t.summary.ilike(pattern) |
                t.subject.ilike(pattern) |
                t.chapter.ilike(pattern) |
                t.topic.ilike(pattern));
      }
      return expression;
    }

    final total = await CatalogueItem.db.count(session, where: buildFilter);
    final items = await CatalogueItem.db.find(
      session,
      where: buildFilter,
      orderByList: (t) => _orderFor(sort, t, orderByPublished),
      limit: limit,
      offset: offset,
    );

    return CataloguePage(
      items: items,
      total: total,
      limit: limit,
      offset: offset,
      hasMore: offset + items.length < total,
    );
  }

  List<Column> _orderFor(
    String sort,
    CatalogueItemTable t,
    bool orderByPublished,
  ) {
    switch (sort) {
      case 'title':
        return [t.title];
      case 'price_asc':
        return [t.pricePaise, t.title];
      case 'price_desc':
        return [t.pricePaise.desc(), t.title];
      case 'recent':
      default:
        if (orderByPublished) {
          return [t.publishedAt.desc(), t.title];
        }
        return [t.updatedAt.desc(), t.title];
    }
  }

  Future<CatalogueItem> _loadOwned(
    Session session,
    UuidValue ownerUserId,
    UuidValue itemId,
  ) async {
    final item = await CatalogueItem.db.findById(session, itemId);
    if (item == null || item.ownerUserId != ownerUserId) {
      // Do not reveal whether another owner's item exists.
      throw CatalogueException(
        code: 'catalogue.not_found',
        message: 'Catalogue item not found.',
      );
    }
    return item;
  }

  Future<CatalogueItem> _loadReviewable(
    Session session,
    UuidValue itemId,
  ) async {
    final item = await CatalogueItem.db.findById(session, itemId);
    if (item == null) {
      throw CatalogueException(
        code: 'catalogue.not_found',
        message: 'Catalogue item not found.',
      );
    }
    if (item.status != CatalogueStatus.submitted) {
      throw CatalogueException(
        code: 'catalogue.invalid_transition',
        message: 'Only submitted items can be reviewed.',
        field: 'status',
      );
    }
    return item;
  }

  Future<CatalogueItem> _decide(
    Session session, {
    required CatalogueItem item,
    required UuidValue reviewerUserId,
    required String action,
    required String status,
    required String? note,
    required bool setPublishedAt,
  }) async {
    final now = _clock().toUtc();
    item
      ..status = status
      ..reviewNote = note
      ..reviewedAt = now
      ..reviewedBy = reviewerUserId
      ..updatedAt = now;
    if (setPublishedAt) item.publishedAt = now;

    await CatalogueItem.db.updateRow(
      session,
      item,
      columns: (t) => [
        t.status,
        t.reviewNote,
        t.reviewedAt,
        t.reviewedBy,
        t.publishedAt,
        t.updatedAt,
      ],
    );
    await audit.record(
      session,
      actorUserId: reviewerUserId,
      action: action,
      targetType: 'catalogue_item',
      targetId: item.id.toString(),
      metadata: {'version': item.version, 'status': status},
    );
    return item;
  }

  Future<void> _snapshot(
    Session session,
    CatalogueItem item, {
    required UuidValue createdBy,
  }) {
    return CatalogueItemVersion.db.insertRow(
      session,
      CatalogueItemVersion(
        itemId: item.id,
        version: item.version,
        title: item.title,
        summary: item.summary,
        description: item.description,
        board: item.board,
        qualification: item.qualification,
        classLevel: item.classLevel,
        stream: item.stream,
        subject: item.subject,
        academicYear: item.academicYear,
        syllabusVersion: item.syllabusVersion,
        chapter: item.chapter,
        topic: item.topic,
        resourceType: item.resourceType,
        language: item.language,
        pricePaise: item.pricePaise,
        currency: item.currency,
        createdBy: createdBy,
        createdAt: item.updatedAt,
      ),
    );
  }

  String? _normalizeStatusFilter(String? status) {
    final normalized = status?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    if (!CatalogueStatus.all.contains(normalized)) {
      throw CatalogueException(
        code: 'catalogue.invalid_field',
        message: 'Unknown catalogue status filter.',
        field: 'status',
      );
    }
    return normalized;
  }

  String _reason(String reason) {
    final trimmed = reason.trim();
    if (trimmed.length < 3 || trimmed.length > 1000) {
      throw CatalogueException(
        code: 'catalogue.invalid_field',
        message: 'A reason between 3 and 1000 characters is required.',
        field: 'reason',
      );
    }
    return trimmed;
  }

  /// Builds a safe ILIKE pattern. Wildcards in user input are escaped so a
  /// search such as `%` cannot turn into a full-table match.
  static String _searchPattern(String term) {
    final escaped = term
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
    return '%$escaped%';
  }
}
