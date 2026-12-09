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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Public catalogue filter and pagination parameters.
///
/// Unknown or empty values are ignored. `limit` is clamped by the server and
/// can never be used to request an unbounded page.
abstract class CatalogueQuery
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogueQuery._({
    this.search,
    this.board,
    this.qualification,
    this.classLevel,
    this.stream,
    this.subject,
    this.resourceType,
    this.language,
    this.sort,
    this.limit,
    this.offset,
  });

  factory CatalogueQuery({
    String? search,
    String? board,
    String? qualification,
    int? classLevel,
    String? stream,
    String? subject,
    String? resourceType,
    String? language,
    String? sort,
    int? limit,
    int? offset,
  }) = _CatalogueQueryImpl;

  factory CatalogueQuery.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogueQuery(
      search: jsonSerialization['search'] as String?,
      board: jsonSerialization['board'] as String?,
      qualification: jsonSerialization['qualification'] as String?,
      classLevel: jsonSerialization['classLevel'] as int?,
      stream: jsonSerialization['stream'] as String?,
      subject: jsonSerialization['subject'] as String?,
      resourceType: jsonSerialization['resourceType'] as String?,
      language: jsonSerialization['language'] as String?,
      sort: jsonSerialization['sort'] as String?,
      limit: jsonSerialization['limit'] as int?,
      offset: jsonSerialization['offset'] as int?,
    );
  }

  String? search;

  String? board;

  String? qualification;

  int? classLevel;

  String? stream;

  String? subject;

  String? resourceType;

  String? language;

  /// recent, title, price_asc or price_desc.
  String? sort;

  int? limit;

  int? offset;

  /// Returns a shallow copy of this [CatalogueQuery]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogueQuery copyWith({
    String? search,
    String? board,
    String? qualification,
    int? classLevel,
    String? stream,
    String? subject,
    String? resourceType,
    String? language,
    String? sort,
    int? limit,
    int? offset,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogueQuery',
      if (search != null) 'search': search,
      if (board != null) 'board': board,
      if (qualification != null) 'qualification': qualification,
      if (classLevel != null) 'classLevel': classLevel,
      if (stream != null) 'stream': stream,
      if (subject != null) 'subject': subject,
      if (resourceType != null) 'resourceType': resourceType,
      if (language != null) 'language': language,
      if (sort != null) 'sort': sort,
      if (limit != null) 'limit': limit,
      if (offset != null) 'offset': offset,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogueQuery',
      if (search != null) 'search': search,
      if (board != null) 'board': board,
      if (qualification != null) 'qualification': qualification,
      if (classLevel != null) 'classLevel': classLevel,
      if (stream != null) 'stream': stream,
      if (subject != null) 'subject': subject,
      if (resourceType != null) 'resourceType': resourceType,
      if (language != null) 'language': language,
      if (sort != null) 'sort': sort,
      if (limit != null) 'limit': limit,
      if (offset != null) 'offset': offset,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogueQueryImpl extends CatalogueQuery {
  _CatalogueQueryImpl({
    String? search,
    String? board,
    String? qualification,
    int? classLevel,
    String? stream,
    String? subject,
    String? resourceType,
    String? language,
    String? sort,
    int? limit,
    int? offset,
  }) : super._(
         search: search,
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

  /// Returns a shallow copy of this [CatalogueQuery]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogueQuery copyWith({
    Object? search = _Undefined,
    Object? board = _Undefined,
    Object? qualification = _Undefined,
    Object? classLevel = _Undefined,
    Object? stream = _Undefined,
    Object? subject = _Undefined,
    Object? resourceType = _Undefined,
    Object? language = _Undefined,
    Object? sort = _Undefined,
    Object? limit = _Undefined,
    Object? offset = _Undefined,
  }) {
    return CatalogueQuery(
      search: search is String? ? search : this.search,
      board: board is String? ? board : this.board,
      qualification: qualification is String?
          ? qualification
          : this.qualification,
      classLevel: classLevel is int? ? classLevel : this.classLevel,
      stream: stream is String? ? stream : this.stream,
      subject: subject is String? ? subject : this.subject,
      resourceType: resourceType is String? ? resourceType : this.resourceType,
      language: language is String? ? language : this.language,
      sort: sort is String? ? sort : this.sort,
      limit: limit is int? ? limit : this.limit,
      offset: offset is int? ? offset : this.offset,
    );
  }
}
