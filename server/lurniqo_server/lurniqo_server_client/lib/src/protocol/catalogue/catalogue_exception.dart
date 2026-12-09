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

/// A validation or state-transition failure at the catalogue boundary.
///
/// Client serialisable so the Flutter app can show a specific field message
/// without parsing server logs.
abstract class CatalogueException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  CatalogueException._({
    required this.code,
    required this.message,
    this.field,
  });

  factory CatalogueException({
    required String code,
    required String message,
    String? field,
  }) = _CatalogueExceptionImpl;

  factory CatalogueException.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogueException(
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String,
      field: jsonSerialization['field'] as String?,
    );
  }

  /// Stable machine-readable code, for example catalogue.invalid_field.
  String code;

  String message;

  /// Field name when the failure belongs to a single input field.
  String? field;

  /// Returns a shallow copy of this [CatalogueException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogueException copyWith({
    String? code,
    String? message,
    String? field,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogueException',
      'code': code,
      'message': message,
      if (field != null) 'field': field,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogueException',
      'code': code,
      'message': message,
      if (field != null) 'field': field,
    };
  }

  @override
  String toString() {
    return 'CatalogueException(code: $code, message: $message, field: $field)';
  }
}

class _Undefined {}

class _CatalogueExceptionImpl extends CatalogueException {
  _CatalogueExceptionImpl({
    required String code,
    required String message,
    String? field,
  }) : super._(
         code: code,
         message: message,
         field: field,
       );

  /// Returns a shallow copy of this [CatalogueException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogueException copyWith({
    String? code,
    String? message,
    Object? field = _Undefined,
  }) {
    return CatalogueException(
      code: code ?? this.code,
      message: message ?? this.message,
      field: field is String? ? field : this.field,
    );
  }
}
