/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:lurniqo_server_client/src/protocol/protocol.dart' as _ikl7b6e3;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../catalogue/catalogue_item.dart' as _ik0l0nnd;

/// A page of catalogue items plus the counters needed for pagination.
abstract class CataloguePage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CataloguePage._({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
    required this.hasMore,
  });

  factory CataloguePage({
    required List<_ik0l0nnd.CatalogueItem> items,
    required int total,
    required int limit,
    required int offset,
    required bool hasMore,
  }) = _CataloguePageImpl;

  factory CataloguePage.fromJson(Map<String, dynamic> jsonSerialization) {
    return CataloguePage(
      items: _ikl7b6e3.Protocol().deserialize<List<_ik0l0nnd.CatalogueItem>>(
        jsonSerialization['items'],
      ),
      total: jsonSerialization['total'] as int,
      limit: jsonSerialization['limit'] as int,
      offset: jsonSerialization['offset'] as int,
      hasMore: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_ik0l0nnd.CatalogueItem> items;

  int total;

  int limit;

  int offset;

  bool hasMore;

  /// Returns a shallow copy of this [CataloguePage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CataloguePage copyWith({
    List<_ik0l0nnd.CatalogueItem>? items,
    int? total,
    int? limit,
    int? offset,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CataloguePage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'total': total,
      'limit': limit,
      'offset': offset,
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CataloguePage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'total': total,
      'limit': limit,
      'offset': offset,
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CataloguePageImpl extends CataloguePage {
  _CataloguePageImpl({
    required List<_ik0l0nnd.CatalogueItem> items,
    required int total,
    required int limit,
    required int offset,
    required bool hasMore,
  }) : super._(
         items: items,
         total: total,
         limit: limit,
         offset: offset,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [CataloguePage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CataloguePage copyWith({
    List<_ik0l0nnd.CatalogueItem>? items,
    int? total,
    int? limit,
    int? offset,
    bool? hasMore,
  }) {
    return CataloguePage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      total: total ?? this.total,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
