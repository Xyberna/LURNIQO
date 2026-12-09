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

/// Immutable snapshot of a catalogue item at a given content version.
///
/// A new row is written for every create or content edit. Review decisions are
/// recorded in the audit trail rather than by mutating historical snapshots.
abstract class CatalogueItemVersion
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogueItemVersion._({
    _isc.UuidValue? id,
    required this.itemId,
    required this.version,
    required this.title,
    required this.summary,
    required this.description,
    required this.board,
    required this.qualification,
    required this.classLevel,
    this.stream,
    required this.subject,
    this.academicYear,
    this.syllabusVersion,
    this.chapter,
    this.topic,
    required this.resourceType,
    required this.language,
    required this.pricePaise,
    required this.currency,
    this.createdBy,
    required this.createdAt,
  }) : id = id ?? const _isc.Uuid().v7obj();

  factory CatalogueItemVersion({
    _isc.UuidValue? id,
    required _isc.UuidValue itemId,
    required int version,
    required String title,
    required String summary,
    required String description,
    required String board,
    required String qualification,
    required int classLevel,
    String? stream,
    required String subject,
    String? academicYear,
    String? syllabusVersion,
    String? chapter,
    String? topic,
    required String resourceType,
    required String language,
    required int pricePaise,
    required String currency,
    _isc.UuidValue? createdBy,
    required DateTime createdAt,
  }) = _CatalogueItemVersionImpl;

  factory CatalogueItemVersion.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CatalogueItemVersion(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      itemId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['itemId']),
      version: jsonSerialization['version'] as int,
      title: jsonSerialization['title'] as String,
      summary: jsonSerialization['summary'] as String,
      description: jsonSerialization['description'] as String,
      board: jsonSerialization['board'] as String,
      qualification: jsonSerialization['qualification'] as String,
      classLevel: jsonSerialization['classLevel'] as int,
      stream: jsonSerialization['stream'] as String?,
      subject: jsonSerialization['subject'] as String,
      academicYear: jsonSerialization['academicYear'] as String?,
      syllabusVersion: jsonSerialization['syllabusVersion'] as String?,
      chapter: jsonSerialization['chapter'] as String?,
      topic: jsonSerialization['topic'] as String?,
      resourceType: jsonSerialization['resourceType'] as String,
      language: jsonSerialization['language'] as String,
      pricePaise: jsonSerialization['pricePaise'] as int,
      currency: jsonSerialization['currency'] as String,
      createdBy: jsonSerialization['createdBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['createdBy'],
            ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  _isc.UuidValue itemId;

  int version;

  String title;

  String summary;

  String description;

  String board;

  String qualification;

  int classLevel;

  String? stream;

  String subject;

  String? academicYear;

  String? syllabusVersion;

  String? chapter;

  String? topic;

  String resourceType;

  String language;

  int pricePaise;

  String currency;

  _isc.UuidValue? createdBy;

  DateTime createdAt;

  /// Returns a shallow copy of this [CatalogueItemVersion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogueItemVersion copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? itemId,
    int? version,
    String? title,
    String? summary,
    String? description,
    String? board,
    String? qualification,
    int? classLevel,
    String? stream,
    String? subject,
    String? academicYear,
    String? syllabusVersion,
    String? chapter,
    String? topic,
    String? resourceType,
    String? language,
    int? pricePaise,
    String? currency,
    _isc.UuidValue? createdBy = const _isc.$UndefinedUuidValue(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogueItemVersion',
      'id': id.toJson(),
      'itemId': itemId.toJson(),
      'version': version,
      'title': title,
      'summary': summary,
      'description': description,
      'board': board,
      'qualification': qualification,
      'classLevel': classLevel,
      if (stream != null) 'stream': stream,
      'subject': subject,
      if (academicYear != null) 'academicYear': academicYear,
      if (syllabusVersion != null) 'syllabusVersion': syllabusVersion,
      if (chapter != null) 'chapter': chapter,
      if (topic != null) 'topic': topic,
      'resourceType': resourceType,
      'language': language,
      'pricePaise': pricePaise,
      'currency': currency,
      if (createdBy != null) 'createdBy': createdBy?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogueItemVersion',
      'id': id.toJson(),
      'itemId': itemId.toJson(),
      'version': version,
      'title': title,
      'summary': summary,
      'description': description,
      'board': board,
      'qualification': qualification,
      'classLevel': classLevel,
      if (stream != null) 'stream': stream,
      'subject': subject,
      if (academicYear != null) 'academicYear': academicYear,
      if (syllabusVersion != null) 'syllabusVersion': syllabusVersion,
      if (chapter != null) 'chapter': chapter,
      if (topic != null) 'topic': topic,
      'resourceType': resourceType,
      'language': language,
      'pricePaise': pricePaise,
      'currency': currency,
      if (createdBy != null) 'createdBy': createdBy?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogueItemVersionImpl extends CatalogueItemVersion {
  _CatalogueItemVersionImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue itemId,
    required int version,
    required String title,
    required String summary,
    required String description,
    required String board,
    required String qualification,
    required int classLevel,
    String? stream,
    required String subject,
    String? academicYear,
    String? syllabusVersion,
    String? chapter,
    String? topic,
    required String resourceType,
    required String language,
    required int pricePaise,
    required String currency,
    _isc.UuidValue? createdBy,
    required DateTime createdAt,
  }) : super._(
         id: id,
         itemId: itemId,
         version: version,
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
         createdBy: createdBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CatalogueItemVersion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogueItemVersion copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? itemId,
    int? version,
    String? title,
    String? summary,
    String? description,
    String? board,
    String? qualification,
    int? classLevel,
    Object? stream = _Undefined,
    String? subject,
    Object? academicYear = _Undefined,
    Object? syllabusVersion = _Undefined,
    Object? chapter = _Undefined,
    Object? topic = _Undefined,
    String? resourceType,
    String? language,
    int? pricePaise,
    String? currency,
    _isc.UuidValue? createdBy = const _isc.$UndefinedUuidValue(),
    DateTime? createdAt,
  }) {
    return CatalogueItemVersion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      version: version ?? this.version,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      board: board ?? this.board,
      qualification: qualification ?? this.qualification,
      classLevel: classLevel ?? this.classLevel,
      stream: stream is String? ? stream : this.stream,
      subject: subject ?? this.subject,
      academicYear: academicYear is String? ? academicYear : this.academicYear,
      syllabusVersion: syllabusVersion is String?
          ? syllabusVersion
          : this.syllabusVersion,
      chapter: chapter is String? ? chapter : this.chapter,
      topic: topic is String? ? topic : this.topic,
      resourceType: resourceType ?? this.resourceType,
      language: language ?? this.language,
      pricePaise: pricePaise ?? this.pricePaise,
      currency: currency ?? this.currency,
      createdBy: createdBy is _isc.UndefinedSentinel
          ? this.createdBy
          : createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
