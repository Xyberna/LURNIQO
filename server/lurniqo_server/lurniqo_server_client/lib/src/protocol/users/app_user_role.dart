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

/// Assignment of a role to an application profile.
abstract class AppUserRole
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AppUserRole._({
    _isc.UuidValue? id,
    required this.userId,
    required this.roleId,
    required this.grantedAt,
    this.grantedBy,
  }) : id = id ?? const _isc.Uuid().v7obj();

  factory AppUserRole({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    required _isc.UuidValue roleId,
    required DateTime grantedAt,
    _isc.UuidValue? grantedBy,
  }) = _AppUserRoleImpl;

  factory AppUserRole.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppUserRole(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      roleId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['roleId']),
      grantedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['grantedAt'],
      ),
      grantedBy: jsonSerialization['grantedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['grantedBy'],
            ),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  _isc.UuidValue userId;

  _isc.UuidValue roleId;

  DateTime grantedAt;

  /// Application user id of the administrator who granted the role.
  _isc.UuidValue? grantedBy;

  /// Returns a shallow copy of this [AppUserRole]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AppUserRole copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? userId,
    _isc.UuidValue? roleId,
    DateTime? grantedAt,
    _isc.UuidValue? grantedBy = const _isc.$UndefinedUuidValue(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppUserRole',
      'id': id.toJson(),
      'userId': userId.toJson(),
      'roleId': roleId.toJson(),
      'grantedAt': grantedAt.toJson(),
      if (grantedBy != null) 'grantedBy': grantedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppUserRole',
      'id': id.toJson(),
      'userId': userId.toJson(),
      'roleId': roleId.toJson(),
      'grantedAt': grantedAt.toJson(),
      if (grantedBy != null) 'grantedBy': grantedBy?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AppUserRoleImpl extends AppUserRole {
  _AppUserRoleImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    required _isc.UuidValue roleId,
    required DateTime grantedAt,
    _isc.UuidValue? grantedBy,
  }) : super._(
         id: id,
         userId: userId,
         roleId: roleId,
         grantedAt: grantedAt,
         grantedBy: grantedBy,
       );

  /// Returns a shallow copy of this [AppUserRole]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AppUserRole copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? userId,
    _isc.UuidValue? roleId,
    DateTime? grantedAt,
    _isc.UuidValue? grantedBy = const _isc.$UndefinedUuidValue(),
  }) {
    return AppUserRole(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      roleId: roleId ?? this.roleId,
      grantedAt: grantedAt ?? this.grantedAt,
      grantedBy: grantedBy is _isc.UndefinedSentinel
          ? this.grantedBy
          : grantedBy,
    );
  }
}
