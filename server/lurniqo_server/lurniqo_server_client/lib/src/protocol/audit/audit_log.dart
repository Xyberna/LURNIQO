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

/// Append-only audit record for privileged and security-relevant actions.
abstract class AuditLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AuditLog._({
    _isc.UuidValue? id,
    this.actorUserId,
    required this.action,
    this.targetType,
    this.targetId,
    this.metadata,
    required this.createdAt,
  }) : id = id ?? const _isc.Uuid().v7obj();

  factory AuditLog({
    _isc.UuidValue? id,
    _isc.UuidValue? actorUserId,
    required String action,
    String? targetType,
    String? targetId,
    String? metadata,
    required DateTime createdAt,
  }) = _AuditLogImpl;

  factory AuditLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuditLog(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      actorUserId: jsonSerialization['actorUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['actorUserId'],
            ),
      action: jsonSerialization['action'] as String,
      targetType: jsonSerialization['targetType'] as String?,
      targetId: jsonSerialization['targetId'] as String?,
      metadata: jsonSerialization['metadata'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  /// Null for system actions.
  _isc.UuidValue? actorUserId;

  /// Stable action code, for example identity.profile.create.
  String action;

  String? targetType;

  String? targetId;

  /// JSON-encoded metadata. Never include tokens or passwords.
  String? metadata;

  DateTime createdAt;

  /// Returns a shallow copy of this [AuditLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AuditLog copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? actorUserId = const _isc.$UndefinedUuidValue(),
    String? action,
    String? targetType,
    String? targetId,
    String? metadata,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuditLog',
      'id': id.toJson(),
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      'action': action,
      if (targetType != null) 'targetType': targetType,
      if (targetId != null) 'targetId': targetId,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuditLog',
      'id': id.toJson(),
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      'action': action,
      if (targetType != null) 'targetType': targetType,
      if (targetId != null) 'targetId': targetId,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuditLogImpl extends AuditLog {
  _AuditLogImpl({
    _isc.UuidValue? id,
    _isc.UuidValue? actorUserId,
    required String action,
    String? targetType,
    String? targetId,
    String? metadata,
    required DateTime createdAt,
  }) : super._(
         id: id,
         actorUserId: actorUserId,
         action: action,
         targetType: targetType,
         targetId: targetId,
         metadata: metadata,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AuditLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AuditLog copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? actorUserId = const _isc.$UndefinedUuidValue(),
    String? action,
    Object? targetType = _Undefined,
    Object? targetId = _Undefined,
    Object? metadata = _Undefined,
    DateTime? createdAt,
  }) {
    return AuditLog(
      id: id ?? this.id,
      actorUserId: actorUserId is _isc.UndefinedSentinel
          ? this.actorUserId
          : actorUserId,
      action: action ?? this.action,
      targetType: targetType is String? ? targetType : this.targetType,
      targetId: targetId is String? ? targetId : this.targetId,
      metadata: metadata is String? ? metadata : this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
