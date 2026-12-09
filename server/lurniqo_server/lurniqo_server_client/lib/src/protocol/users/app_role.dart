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

/// A LURNIQO role. Roles are granted only by trusted server-side workflows.
abstract class AppRole
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AppRole._({
    _isc.UuidValue? id,
    required this.code,
    required this.name,
    required this.description,
    required this.createdAt,
  }) : id = id ?? const _isc.Uuid().v7obj();

  factory AppRole({
    _isc.UuidValue? id,
    required String code,
    required String name,
    required String description,
    required DateTime createdAt,
  }) = _AppRoleImpl;

  factory AppRole.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppRole(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  /// Stable machine code, for example student or admin.
  String code;

  String name;

  String description;

  DateTime createdAt;

  /// Returns a shallow copy of this [AppRole]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AppRole copyWith({
    _isc.UuidValue? id,
    String? code,
    String? name,
    String? description,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppRole',
      'id': id.toJson(),
      'code': code,
      'name': name,
      'description': description,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppRole',
      'id': id.toJson(),
      'code': code,
      'name': name,
      'description': description,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AppRoleImpl extends AppRole {
  _AppRoleImpl({
    _isc.UuidValue? id,
    required String code,
    required String name,
    required String description,
    required DateTime createdAt,
  }) : super._(
         id: id,
         code: code,
         name: name,
         description: description,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AppRole]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AppRole copyWith({
    _isc.UuidValue? id,
    String? code,
    String? name,
    String? description,
    DateTime? createdAt,
  }) {
    return AppRole(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
