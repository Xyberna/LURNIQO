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

/// An educational catalogue resource owned by a seller, contributor or the
/// platform.
///
/// This is the educational record, not the commercial product. Prices are
/// stored here only as the seller's asking price in integer paise; commercial
/// products, bundles and commissions are modelled separately in Stage 5.
abstract class CatalogueItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogueItem._({
    _isc.UuidValue? id,
    this.ownerUserId,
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
    required this.status,
    required this.pricePaise,
    required this.currency,
    required this.version,
    this.submittedAt,
    this.publishedAt,
    this.reviewNote,
    this.reviewedAt,
    this.reviewedBy,
    required this.createdAt,
    required this.updatedAt,
  }) : id = id ?? const _isc.Uuid().v7obj();

  factory CatalogueItem({
    _isc.UuidValue? id,
    _isc.UuidValue? ownerUserId,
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
    required String status,
    required int pricePaise,
    required String currency,
    required int version,
    DateTime? submittedAt,
    DateTime? publishedAt,
    String? reviewNote,
    DateTime? reviewedAt,
    _isc.UuidValue? reviewedBy,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CatalogueItemImpl;

  factory CatalogueItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogueItem(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      ownerUserId: jsonSerialization['ownerUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['ownerUserId'],
            ),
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
      status: jsonSerialization['status'] as String,
      pricePaise: jsonSerialization['pricePaise'] as int,
      currency: jsonSerialization['currency'] as String,
      version: jsonSerialization['version'] as int,
      submittedAt: jsonSerialization['submittedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['submittedAt'],
            ),
      publishedAt: jsonSerialization['publishedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['publishedAt'],
            ),
      reviewNote: jsonSerialization['reviewNote'] as String?,
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['reviewedAt'],
            ),
      reviewedBy: jsonSerialization['reviewedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['reviewedBy'],
            ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  /// Local owner. Null means the platform owns the record.
  _isc.UuidValue? ownerUserId;

  String title;

  String summary;

  String description;

  /// One of the boards in the versioned catalogue rules.
  String board;

  /// primary, middle, secondary or senior_secondary.
  String qualification;

  /// Class level 1-12.
  int classLevel;

  /// Required for classes 11-12; null otherwise.
  String? stream;

  String subject;

  String? academicYear;

  String? syllabusVersion;

  String? chapter;

  String? topic;

  String resourceType;

  String language;

  /// draft, submitted, changes_requested, rejected, published or unpublished.
  String status;

  /// Seller asking price in integer paise. Never a floating point value.
  int pricePaise;

  String currency;

  /// Incremented on every content edit.
  int version;

  DateTime? submittedAt;

  DateTime? publishedAt;

  /// Latest reviewer note, when a review decision included a reason.
  String? reviewNote;

  DateTime? reviewedAt;

  _isc.UuidValue? reviewedBy;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [CatalogueItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogueItem copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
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
    String? status,
    int? pricePaise,
    String? currency,
    int? version,
    DateTime? submittedAt = const _isc.$UndefinedDateTime(),
    DateTime? publishedAt = const _isc.$UndefinedDateTime(),
    String? reviewNote,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? reviewedBy = const _isc.$UndefinedUuidValue(),
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogueItem',
      'id': id.toJson(),
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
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
      'status': status,
      'pricePaise': pricePaise,
      'currency': currency,
      'version': version,
      if (submittedAt != null) 'submittedAt': submittedAt?.toJson(),
      if (publishedAt != null) 'publishedAt': publishedAt?.toJson(),
      if (reviewNote != null) 'reviewNote': reviewNote,
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewedBy != null) 'reviewedBy': reviewedBy?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogueItem',
      'id': id.toJson(),
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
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
      'status': status,
      'pricePaise': pricePaise,
      'currency': currency,
      'version': version,
      if (submittedAt != null) 'submittedAt': submittedAt?.toJson(),
      if (publishedAt != null) 'publishedAt': publishedAt?.toJson(),
      if (reviewNote != null) 'reviewNote': reviewNote,
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewedBy != null) 'reviewedBy': reviewedBy?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogueItemImpl extends CatalogueItem {
  _CatalogueItemImpl({
    _isc.UuidValue? id,
    _isc.UuidValue? ownerUserId,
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
    required String status,
    required int pricePaise,
    required String currency,
    required int version,
    DateTime? submittedAt,
    DateTime? publishedAt,
    String? reviewNote,
    DateTime? reviewedAt,
    _isc.UuidValue? reviewedBy,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         ownerUserId: ownerUserId,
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
         status: status,
         pricePaise: pricePaise,
         currency: currency,
         version: version,
         submittedAt: submittedAt,
         publishedAt: publishedAt,
         reviewNote: reviewNote,
         reviewedAt: reviewedAt,
         reviewedBy: reviewedBy,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CatalogueItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogueItem copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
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
    String? status,
    int? pricePaise,
    String? currency,
    int? version,
    DateTime? submittedAt = const _isc.$UndefinedDateTime(),
    DateTime? publishedAt = const _isc.$UndefinedDateTime(),
    Object? reviewNote = _Undefined,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? reviewedBy = const _isc.$UndefinedUuidValue(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CatalogueItem(
      id: id ?? this.id,
      ownerUserId: ownerUserId is _isc.UndefinedSentinel
          ? this.ownerUserId
          : ownerUserId,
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
      status: status ?? this.status,
      pricePaise: pricePaise ?? this.pricePaise,
      currency: currency ?? this.currency,
      version: version ?? this.version,
      submittedAt: submittedAt is _isc.UndefinedSentinel
          ? this.submittedAt
          : submittedAt,
      publishedAt: publishedAt is _isc.UndefinedSentinel
          ? this.publishedAt
          : publishedAt,
      reviewNote: reviewNote is String? ? reviewNote : this.reviewNote,
      reviewedAt: reviewedAt is _isc.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
      reviewedBy: reviewedBy is _isc.UndefinedSentinel
          ? this.reviewedBy
          : reviewedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
