import 'package:serverpod/serverpod.dart';

import '../access/permissions.dart';
import '../access/request_access.dart';
import '../generated/protocol.dart';
import 'catalogue_service.dart';

/// Authenticated authoring surface for sellers, contributors and the platform.
class SellerCatalogueEndpoint extends Endpoint {
  SellerCatalogueEndpoint({CatalogueService? service})
    : _service = service ?? CatalogueService();

  final CatalogueService _service;

  @override
  bool get requireLogin => true;

  Future<CataloguePage> myItems(
    Session session, {
    String? status,
    int? limit,
    int? offset,
  }) async {
    final userId = RequestAccess.requireUserId(session);
    return _service.listForOwner(
      session,
      ownerUserId: userId,
      status: status,
      limit: limit,
      offset: offset,
    );
  }

  Future<CatalogueItem> createDraft(
    Session session,
    CatalogueItemInput input,
  ) async {
    RequestAccess.requirePermission(session, Permissions.resourceCreate);
    final userId = RequestAccess.requireUserId(session);
    return _service.createDraft(
      session,
      ownerUserId: userId,
      input: input,
    );
  }

  Future<CatalogueItem> updateDraft(
    Session session,
    UuidValue id,
    CatalogueItemInput input,
  ) async {
    RequestAccess.requirePermission(session, Permissions.resourceUpdateOwn);
    final userId = RequestAccess.requireUserId(session);
    return _service.updateDraft(
      session,
      ownerUserId: userId,
      itemId: id,
      input: input,
    );
  }

  Future<CatalogueItem> submit(Session session, UuidValue id) async {
    RequestAccess.requirePermission(session, Permissions.resourceSubmit);
    final userId = RequestAccess.requireUserId(session);
    return _service.submit(session, ownerUserId: userId, itemId: id);
  }

  Future<CatalogueItem> withdraw(Session session, UuidValue id) async {
    RequestAccess.requirePermission(session, Permissions.resourceSubmit);
    final userId = RequestAccess.requireUserId(session);
    return _service.withdraw(session, ownerUserId: userId, itemId: id);
  }
}
