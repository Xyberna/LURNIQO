import 'package:serverpod/serverpod.dart';

import '../access/permissions.dart';
import '../access/request_access.dart';
import '../generated/protocol.dart';
import 'catalogue_service.dart';

/// Reviewer and moderator surface for catalogue submissions.
///
/// The endpoint checks permission scopes before delegating to the service. A
/// seller can never approve their own item because the seller endpoints simply
/// do not expose review decisions.
class ReviewCatalogueEndpoint extends Endpoint {
  ReviewCatalogueEndpoint({CatalogueService? service})
    : _service = service ?? CatalogueService();

  final CatalogueService _service;

  @override
  bool get requireLogin => true;

  Future<CataloguePage> queue(
    Session session, {
    int? limit,
    int? offset,
  }) async {
    RequestAccess.requirePermission(session, Permissions.resourceReview);
    return _service.reviewQueue(session, limit: limit, offset: offset);
  }

  Future<CatalogueItem> publish(Session session, UuidValue id) async {
    RequestAccess.requirePermission(session, Permissions.resourcePublish);
    final reviewerId = RequestAccess.requireUserId(session);
    return _service.publish(
      session,
      reviewerUserId: reviewerId,
      itemId: id,
    );
  }

  Future<CatalogueItem> requestChanges(
    Session session,
    UuidValue id,
    String reason,
  ) async {
    RequestAccess.requirePermission(
      session,
      Permissions.resourceRequestChanges,
    );
    final reviewerId = RequestAccess.requireUserId(session);
    return _service.requestChanges(
      session,
      reviewerUserId: reviewerId,
      itemId: id,
      reason: reason,
    );
  }

  Future<CatalogueItem> reject(
    Session session,
    UuidValue id,
    String reason,
  ) async {
    RequestAccess.requirePermission(session, Permissions.moderationDecide);
    final reviewerId = RequestAccess.requireUserId(session);
    return _service.reject(
      session,
      reviewerUserId: reviewerId,
      itemId: id,
      reason: reason,
    );
  }

  Future<CatalogueItem> unpublish(
    Session session,
    UuidValue id,
    String? reason,
  ) async {
    RequestAccess.requirePermission(session, Permissions.resourceUnpublish);
    final reviewerId = RequestAccess.requireUserId(session);
    return _service.unpublish(
      session,
      reviewerUserId: reviewerId,
      itemId: id,
      reason: reason,
    );
  }
}
