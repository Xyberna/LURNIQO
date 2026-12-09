import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'catalogue_rules.dart';
import 'catalogue_service.dart';

/// Public, read-only catalogue surface.
///
/// Only published items are reachable here. Drafts and review outcomes are
/// never included in public pages or detail responses.
class CatalogueEndpoint extends Endpoint {
  CatalogueEndpoint({CatalogueService? service})
    : _service = service ?? CatalogueService();

  final CatalogueService _service;

  @override
  bool get requireLogin => false;

  Future<CatalogueTaxonomy> taxonomy(Session session) async {
    return CatalogueRules.taxonomy();
  }

  Future<CataloguePage> list(Session session, CatalogueQuery query) {
    return _service.listPublished(session, query);
  }

  Future<CatalogueItem?> get(Session session, UuidValue id) {
    return _service.getPublished(session, id);
  }
}
