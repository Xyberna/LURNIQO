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

/// Versioned taxonomy values available to catalogue filters and authoring.
abstract class CatalogueTaxonomy
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogueTaxonomy._({
    required this.boards,
    required this.qualifications,
    required this.classLevels,
    required this.streams,
    required this.subjects,
    required this.resourceTypes,
    required this.languages,
    required this.statuses,
    required this.sortOptions,
  });

  factory CatalogueTaxonomy({
    required List<String> boards,
    required List<String> qualifications,
    required List<int> classLevels,
    required List<String> streams,
    required List<String> subjects,
    required List<String> resourceTypes,
    required List<String> languages,
    required List<String> statuses,
    required List<String> sortOptions,
  }) = _CatalogueTaxonomyImpl;

  factory CatalogueTaxonomy.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogueTaxonomy(
      boards: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['boards'],
      ),
      qualifications: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['qualifications'],
      ),
      classLevels: _ikl7b6e3.Protocol().deserialize<List<int>>(
        jsonSerialization['classLevels'],
      ),
      streams: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['streams'],
      ),
      subjects: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['subjects'],
      ),
      resourceTypes: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['resourceTypes'],
      ),
      languages: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['languages'],
      ),
      statuses: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['statuses'],
      ),
      sortOptions: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['sortOptions'],
      ),
    );
  }

  List<String> boards;

  List<String> qualifications;

  List<int> classLevels;

  List<String> streams;

  List<String> subjects;

  List<String> resourceTypes;

  List<String> languages;

  List<String> statuses;

  List<String> sortOptions;

  /// Returns a shallow copy of this [CatalogueTaxonomy]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogueTaxonomy copyWith({
    List<String>? boards,
    List<String>? qualifications,
    List<int>? classLevels,
    List<String>? streams,
    List<String>? subjects,
    List<String>? resourceTypes,
    List<String>? languages,
    List<String>? statuses,
    List<String>? sortOptions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogueTaxonomy',
      'boards': boards.toJson(),
      'qualifications': qualifications.toJson(),
      'classLevels': classLevels.toJson(),
      'streams': streams.toJson(),
      'subjects': subjects.toJson(),
      'resourceTypes': resourceTypes.toJson(),
      'languages': languages.toJson(),
      'statuses': statuses.toJson(),
      'sortOptions': sortOptions.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogueTaxonomy',
      'boards': boards.toJson(),
      'qualifications': qualifications.toJson(),
      'classLevels': classLevels.toJson(),
      'streams': streams.toJson(),
      'subjects': subjects.toJson(),
      'resourceTypes': resourceTypes.toJson(),
      'languages': languages.toJson(),
      'statuses': statuses.toJson(),
      'sortOptions': sortOptions.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CatalogueTaxonomyImpl extends CatalogueTaxonomy {
  _CatalogueTaxonomyImpl({
    required List<String> boards,
    required List<String> qualifications,
    required List<int> classLevels,
    required List<String> streams,
    required List<String> subjects,
    required List<String> resourceTypes,
    required List<String> languages,
    required List<String> statuses,
    required List<String> sortOptions,
  }) : super._(
         boards: boards,
         qualifications: qualifications,
         classLevels: classLevels,
         streams: streams,
         subjects: subjects,
         resourceTypes: resourceTypes,
         languages: languages,
         statuses: statuses,
         sortOptions: sortOptions,
       );

  /// Returns a shallow copy of this [CatalogueTaxonomy]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogueTaxonomy copyWith({
    List<String>? boards,
    List<String>? qualifications,
    List<int>? classLevels,
    List<String>? streams,
    List<String>? subjects,
    List<String>? resourceTypes,
    List<String>? languages,
    List<String>? statuses,
    List<String>? sortOptions,
  }) {
    return CatalogueTaxonomy(
      boards: boards ?? this.boards.map((e0) => e0).toList(),
      qualifications:
          qualifications ?? this.qualifications.map((e0) => e0).toList(),
      classLevels: classLevels ?? this.classLevels.map((e0) => e0).toList(),
      streams: streams ?? this.streams.map((e0) => e0).toList(),
      subjects: subjects ?? this.subjects.map((e0) => e0).toList(),
      resourceTypes:
          resourceTypes ?? this.resourceTypes.map((e0) => e0).toList(),
      languages: languages ?? this.languages.map((e0) => e0).toList(),
      statuses: statuses ?? this.statuses.map((e0) => e0).toList(),
      sortOptions: sortOptions ?? this.sortOptions.map((e0) => e0).toList(),
    );
  }
}
