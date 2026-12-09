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

/// Editable catalogue metadata supplied by an author.
///
/// The server validates every field against the versioned catalogue rules and
/// ignores client-supplied status, ownership or version values.
abstract class CatalogueItemInput
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogueItemInput._({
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
  });

  factory CatalogueItemInput({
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
  }) = _CatalogueItemInputImpl;

  factory CatalogueItemInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogueItemInput(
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
    );
  }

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

  /// Returns a shallow copy of this [CatalogueItemInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogueItemInput copyWith({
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
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogueItemInput',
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
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogueItemInput',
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
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogueItemInputImpl extends CatalogueItemInput {
  _CatalogueItemInputImpl({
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
  }) : super._(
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
       );

  /// Returns a shallow copy of this [CatalogueItemInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogueItemInput copyWith({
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
  }) {
    return CatalogueItemInput(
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
    );
  }
}
