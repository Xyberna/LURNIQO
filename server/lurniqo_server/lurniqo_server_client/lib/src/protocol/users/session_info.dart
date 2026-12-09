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

/// The authenticated caller's local LURNIQO profile and effective access.
///
/// Returned only to the authenticated user. Permissions are the server-side
/// effective set for this session; clients may use them for UI gating but must
/// never be trusted to enforce them.
abstract class LurniqoSessionInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LurniqoSessionInfo._({
    required this.userId,
    this.displayName,
    this.email,
    required this.emailVerified,
    required this.status,
    required this.roles,
    required this.permissions,
    required this.identityConfigured,
    this.tokenExpiresAt,
  });

  factory LurniqoSessionInfo({
    required String userId,
    String? displayName,
    String? email,
    required bool emailVerified,
    required String status,
    required List<String> roles,
    required List<String> permissions,
    required bool identityConfigured,
    DateTime? tokenExpiresAt,
  }) = _LurniqoSessionInfoImpl;

  factory LurniqoSessionInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return LurniqoSessionInfo(
      userId: jsonSerialization['userId'] as String,
      displayName: jsonSerialization['displayName'] as String?,
      email: jsonSerialization['email'] as String?,
      emailVerified: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['emailVerified'],
      ),
      status: jsonSerialization['status'] as String,
      roles: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['roles'],
      ),
      permissions: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['permissions'],
      ),
      identityConfigured: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['identityConfigured'],
      ),
      tokenExpiresAt: jsonSerialization['tokenExpiresAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['tokenExpiresAt'],
            ),
    );
  }

  String userId;

  String? displayName;

  String? email;

  bool emailVerified;

  String status;

  List<String> roles;

  List<String> permissions;

  bool identityConfigured;

  DateTime? tokenExpiresAt;

  /// Returns a shallow copy of this [LurniqoSessionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LurniqoSessionInfo copyWith({
    String? userId,
    String? displayName,
    String? email,
    bool? emailVerified,
    String? status,
    List<String>? roles,
    List<String>? permissions,
    bool? identityConfigured,
    DateTime? tokenExpiresAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LurniqoSessionInfo',
      'userId': userId,
      if (displayName != null) 'displayName': displayName,
      if (email != null) 'email': email,
      'emailVerified': emailVerified,
      'status': status,
      'roles': roles.toJson(),
      'permissions': permissions.toJson(),
      'identityConfigured': identityConfigured,
      if (tokenExpiresAt != null) 'tokenExpiresAt': tokenExpiresAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LurniqoSessionInfo',
      'userId': userId,
      if (displayName != null) 'displayName': displayName,
      if (email != null) 'email': email,
      'emailVerified': emailVerified,
      'status': status,
      'roles': roles.toJson(),
      'permissions': permissions.toJson(),
      'identityConfigured': identityConfigured,
      if (tokenExpiresAt != null) 'tokenExpiresAt': tokenExpiresAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LurniqoSessionInfoImpl extends LurniqoSessionInfo {
  _LurniqoSessionInfoImpl({
    required String userId,
    String? displayName,
    String? email,
    required bool emailVerified,
    required String status,
    required List<String> roles,
    required List<String> permissions,
    required bool identityConfigured,
    DateTime? tokenExpiresAt,
  }) : super._(
         userId: userId,
         displayName: displayName,
         email: email,
         emailVerified: emailVerified,
         status: status,
         roles: roles,
         permissions: permissions,
         identityConfigured: identityConfigured,
         tokenExpiresAt: tokenExpiresAt,
       );

  /// Returns a shallow copy of this [LurniqoSessionInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LurniqoSessionInfo copyWith({
    String? userId,
    Object? displayName = _Undefined,
    Object? email = _Undefined,
    bool? emailVerified,
    String? status,
    List<String>? roles,
    List<String>? permissions,
    bool? identityConfigured,
    DateTime? tokenExpiresAt = const _isc.$UndefinedDateTime(),
  }) {
    return LurniqoSessionInfo(
      userId: userId ?? this.userId,
      displayName: displayName is String? ? displayName : this.displayName,
      email: email is String? ? email : this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      status: status ?? this.status,
      roles: roles ?? this.roles.map((e0) => e0).toList(),
      permissions: permissions ?? this.permissions.map((e0) => e0).toList(),
      identityConfigured: identityConfigured ?? this.identityConfigured,
      tokenExpiresAt: tokenExpiresAt is _isc.UndefinedSentinel
          ? this.tokenExpiresAt
          : tokenExpiresAt,
    );
  }
}
