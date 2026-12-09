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

/// A LURNIQO application profile linked to a stable XyberIdentity subject.
///
/// LURNIQO never stores passwords or credential hashes. The identity-provider
/// subject is the only link to the external identity record.
abstract class AppUser
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AppUser._({
    _isc.UuidValue? id,
    required this.xyberSubject,
    this.email,
    required this.emailVerified,
    this.displayName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.lastSeenAt,
  }) : id = id ?? const _isc.Uuid().v7obj();

  factory AppUser({
    _isc.UuidValue? id,
    required String xyberSubject,
    String? email,
    required bool emailVerified,
    String? displayName,
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? lastSeenAt,
  }) = _AppUserImpl;

  factory AppUser.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppUser(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      xyberSubject: jsonSerialization['xyberSubject'] as String,
      email: jsonSerialization['email'] as String?,
      emailVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['emailVerified'],
      ),
      displayName: jsonSerialization['displayName'] as String?,
      status: jsonSerialization['status'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastSeenAt'],
            ),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  /// Stable `sub` claim issued by XyberIdentity. Unique per provider.
  String xyberSubject;

  /// Verified email claim, if the provider supplied one.
  String? email;

  bool emailVerified;

  /// Display name from the provider profile; editable locally later.
  String? displayName;

  /// Lifecycle: active, disabled or pending_deletion.
  String status;

  DateTime createdAt;

  DateTime updatedAt;

  DateTime? lastSeenAt;

  /// Returns a shallow copy of this [AppUser]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AppUser copyWith({
    _isc.UuidValue? id,
    String? xyberSubject,
    String? email,
    bool? emailVerified,
    String? displayName,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppUser',
      'id': id.toJson(),
      'xyberSubject': xyberSubject,
      if (email != null) 'email': email,
      'emailVerified': emailVerified,
      if (displayName != null) 'displayName': displayName,
      'status': status,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppUser',
      'id': id.toJson(),
      'xyberSubject': xyberSubject,
      if (email != null) 'email': email,
      'emailVerified': emailVerified,
      if (displayName != null) 'displayName': displayName,
      'status': status,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AppUserImpl extends AppUser {
  _AppUserImpl({
    _isc.UuidValue? id,
    required String xyberSubject,
    String? email,
    required bool emailVerified,
    String? displayName,
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? lastSeenAt,
  }) : super._(
         id: id,
         xyberSubject: xyberSubject,
         email: email,
         emailVerified: emailVerified,
         displayName: displayName,
         status: status,
         createdAt: createdAt,
         updatedAt: updatedAt,
         lastSeenAt: lastSeenAt,
       );

  /// Returns a shallow copy of this [AppUser]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AppUser copyWith({
    _isc.UuidValue? id,
    String? xyberSubject,
    Object? email = _Undefined,
    bool? emailVerified,
    Object? displayName = _Undefined,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
  }) {
    return AppUser(
      id: id ?? this.id,
      xyberSubject: xyberSubject ?? this.xyberSubject,
      email: email is String? ? email : this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      displayName: displayName is String? ? displayName : this.displayName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSeenAt: lastSeenAt is _isc.UndefinedSentinel
          ? this.lastSeenAt
          : lastSeenAt,
    );
  }
}
