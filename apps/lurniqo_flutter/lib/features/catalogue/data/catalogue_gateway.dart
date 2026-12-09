import 'package:lurniqo_server_client/lurniqo_server_client.dart';

/// Public catalogue reads used by the discovery surfaces.
///
/// Keeping the calls behind an interface lets widget tests provide deterministic
/// pages without a running backend.
abstract interface class CatalogueGateway {
  Future<CatalogueTaxonomy> taxonomy();

  Future<CataloguePage> list(CatalogueQuery query);

  Future<CatalogueItem?> get(UuidValue id);
}

/// Production implementation backed by the generated Serverpod client.
class ServerpodCatalogueGateway implements CatalogueGateway {
  const ServerpodCatalogueGateway(this._client);

  final Client _client;

  @override
  Future<CatalogueTaxonomy> taxonomy() => _client.catalogue.taxonomy();

  @override
  Future<CataloguePage> list(CatalogueQuery query) =>
      _client.catalogue.list(query);

  @override
  Future<CatalogueItem?> get(UuidValue id) => _client.catalogue.get(id);
}
