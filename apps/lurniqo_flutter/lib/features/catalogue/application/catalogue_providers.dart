import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../../core/networking/serverpod_client.dart';
import '../data/catalogue_gateway.dart';

const _unset = Object();

/// Immutable public catalogue query state. Filter changes always reset the
/// offset so a page cannot silently point past the new result set.
class CatalogueFilter {
  const CatalogueFilter({
    this.search,
    this.board,
    this.qualification,
    this.classLevel,
    this.stream,
    this.subject,
    this.resourceType,
    this.language,
    this.sort = 'recent',
    this.offset = 0,
    this.limit = 12,
  });

  final String? search;
  final String? board;
  final String? qualification;
  final int? classLevel;
  final String? stream;
  final String? subject;
  final String? resourceType;
  final String? language;
  final String sort;
  final int offset;
  final int limit;

  bool get hasFilters =>
      _hasText(search) ||
      board != null ||
      qualification != null ||
      classLevel != null ||
      stream != null ||
      subject != null ||
      resourceType != null ||
      language != null;

  CatalogueQuery toQuery() {
    return CatalogueQuery(
      search: _trimmed(search),
      board: board,
      qualification: qualification,
      classLevel: classLevel,
      stream: stream,
      subject: subject,
      resourceType: resourceType,
      language: language,
      sort: sort,
      limit: limit,
      offset: offset,
    );
  }

  CatalogueFilter copyWith({
    Object? search = _unset,
    Object? board = _unset,
    Object? qualification = _unset,
    Object? classLevel = _unset,
    Object? stream = _unset,
    Object? subject = _unset,
    Object? resourceType = _unset,
    Object? language = _unset,
    String? sort,
    int? offset,
    int? limit,
  }) {
    return CatalogueFilter(
      search: identical(search, _unset) ? this.search : search as String?,
      board: identical(board, _unset) ? this.board : board as String?,
      qualification: identical(qualification, _unset)
          ? this.qualification
          : qualification as String?,
      classLevel: identical(classLevel, _unset)
          ? this.classLevel
          : classLevel as int?,
      stream: identical(stream, _unset) ? this.stream : stream as String?,
      subject: identical(subject, _unset) ? this.subject : subject as String?,
      resourceType: identical(resourceType, _unset)
          ? this.resourceType
          : resourceType as String?,
      language: identical(language, _unset)
          ? this.language
          : language as String?,
      sort: sort ?? this.sort,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }

  static bool _hasText(String? value) =>
      value != null && value.trim().isNotEmpty;

  static String? _trimmed(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class CatalogueFilterController extends Notifier<CatalogueFilter> {
  @override
  CatalogueFilter build() => const CatalogueFilter();

  void setSearch(String? value) {
    state = state.copyWith(search: value, offset: 0);
  }

  void setBoard(String? value) {
    state = state.copyWith(board: value, offset: 0);
  }

  void setQualification(String? value) {
    state = state.copyWith(qualification: value, offset: 0);
  }

  void setClassLevel(int? value) {
    state = state.copyWith(classLevel: value, offset: 0);
  }

  void setStream(String? value) {
    state = state.copyWith(stream: value, offset: 0);
  }

  void setSubject(String? value) {
    state = state.copyWith(subject: value, offset: 0);
  }

  void setResourceType(String? value) {
    state = state.copyWith(resourceType: value, offset: 0);
  }

  void setLanguage(String? value) {
    state = state.copyWith(language: value, offset: 0);
  }

  void setSort(String value) {
    state = state.copyWith(sort: value, offset: 0);
  }

  void clearFilters() {
    state = CatalogueFilter(limit: state.limit, sort: state.sort);
  }

  void nextPage() {
    state = state.copyWith(offset: state.offset + state.limit);
  }

  void previousPage() {
    final next = state.offset - state.limit;
    state = state.copyWith(offset: next < 0 ? 0 : next);
  }
}

/// Catalogue data source used by the discovery surfaces.
final catalogueGatewayProvider = Provider<CatalogueGateway>((ref) {
  return ServerpodCatalogueGateway(ref.watch(serverpodClientProvider));
});

/// Taxonomy values published by the backend.
final catalogueTaxonomyProvider = FutureProvider<CatalogueTaxonomy>((ref) {
  return ref.watch(catalogueGatewayProvider).taxonomy();
});

/// The active public search and filter state.
final catalogueFilterProvider =
    NotifierProvider<CatalogueFilterController, CatalogueFilter>(
      CatalogueFilterController.new,
    );

/// The current page of published catalogue items.
final cataloguePageProvider = FutureProvider<CataloguePage>((ref) {
  final query = ref.watch(catalogueFilterProvider).toQuery();
  return ref.watch(catalogueGatewayProvider).list(query);
});

/// A single published catalogue item, or `null` when it is not public.
final catalogueItemProvider = FutureProvider.family<CatalogueItem?, UuidValue>((
  ref,
  id,
) {
  return ref.watch(catalogueGatewayProvider).get(id);
});
