/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'audit/audit_log.dart' as _irpmza1e;
import 'catalogue/catalogue_exception.dart' as _iv49lmtf;
import 'catalogue/catalogue_item.dart' as _i6xlne3j;
import 'catalogue/catalogue_item_input.dart' as _ic03xyo2;
import 'catalogue/catalogue_item_version.dart' as _i1jnlt4g;
import 'catalogue/catalogue_page.dart' as _iu5t0ys7;
import 'catalogue/catalogue_query.dart' as _i8a1rbj8;
import 'catalogue/catalogue_taxonomy.dart' as _i9javxao;
import 'identity/identity_configuration.dart' as _ipj1cdu8;
import 'users/app_role.dart' as _i56x8vhj;
import 'users/app_user.dart' as _iczy18ft;
import 'users/app_user_role.dart' as _iwk5wtch;
import 'users/session_info.dart' as _i0wynyev;
export 'audit/audit_log.dart';
export 'catalogue/catalogue_exception.dart';
export 'catalogue/catalogue_item.dart';
export 'catalogue/catalogue_item_input.dart';
export 'catalogue/catalogue_item_version.dart';
export 'catalogue/catalogue_page.dart';
export 'catalogue/catalogue_query.dart';
export 'catalogue/catalogue_taxonomy.dart';
export 'identity/identity_configuration.dart';
export 'users/app_role.dart';
export 'users/app_user.dart';
export 'users/app_user_role.dart';
export 'users/session_info.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_irpmza1e.AuditLog>,
          _isc.getType<_iv49lmtf.CatalogueException>,
          _isc.getType<_i6xlne3j.CatalogueItem>,
          _isc.getType<_ic03xyo2.CatalogueItemInput>,
          _isc.getType<_i1jnlt4g.CatalogueItemVersion>,
          _isc.getType<_iu5t0ys7.CataloguePage>,
          _isc.getType<_i8a1rbj8.CatalogueQuery>,
          _isc.getType<_i9javxao.CatalogueTaxonomy>,
          _isc.getType<_ipj1cdu8.IdentityConfiguration>,
          _isc.getType<_i56x8vhj.AppRole>,
          _isc.getType<_iczy18ft.AppUser>,
          _isc.getType<_iwk5wtch.AppUserRole>,
          _isc.getType<_i0wynyev.LurniqoSessionInfo>,
          _isc.getType<_irpmza1e.AuditLog?>,
          _isc.getType<_iv49lmtf.CatalogueException?>,
          _isc.getType<_i6xlne3j.CatalogueItem?>,
          _isc.getType<_ic03xyo2.CatalogueItemInput?>,
          _isc.getType<_i1jnlt4g.CatalogueItemVersion?>,
          _isc.getType<_iu5t0ys7.CataloguePage?>,
          _isc.getType<_i8a1rbj8.CatalogueQuery?>,
          _isc.getType<_i9javxao.CatalogueTaxonomy?>,
          _isc.getType<_ipj1cdu8.IdentityConfiguration?>,
          _isc.getType<_i56x8vhj.AppRole?>,
          _isc.getType<_iczy18ft.AppUser?>,
          _isc.getType<_iwk5wtch.AppUserRole?>,
          _isc.getType<_i0wynyev.LurniqoSessionInfo?>,
          _isc.getType<List<_i6xlne3j.CatalogueItem>>,
          _isc.getType<List<String>>,
          _isc.getType<List<int>>,
        ],
        modules: const [],
        classNames: const [
          'AuditLog',
          'CatalogueException',
          'CatalogueItem',
          'CatalogueItemInput',
          'CatalogueItemVersion',
          'CataloguePage',
          'CatalogueQuery',
          'CatalogueTaxonomy',
          'IdentityConfiguration',
          'AppRole',
          'AppUser',
          'AppUserRole',
          'LurniqoSessionInfo',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _irpmza1e.AuditLog) {
      return _irpmza1e.AuditLog.fromJson(data) as T;
    }
    if (t == _iv49lmtf.CatalogueException) {
      return _iv49lmtf.CatalogueException.fromJson(data) as T;
    }
    if (t == _i6xlne3j.CatalogueItem) {
      return _i6xlne3j.CatalogueItem.fromJson(data) as T;
    }
    if (t == _ic03xyo2.CatalogueItemInput) {
      return _ic03xyo2.CatalogueItemInput.fromJson(data) as T;
    }
    if (t == _i1jnlt4g.CatalogueItemVersion) {
      return _i1jnlt4g.CatalogueItemVersion.fromJson(data) as T;
    }
    if (t == _iu5t0ys7.CataloguePage) {
      return _iu5t0ys7.CataloguePage.fromJson(data) as T;
    }
    if (t == _i8a1rbj8.CatalogueQuery) {
      return _i8a1rbj8.CatalogueQuery.fromJson(data) as T;
    }
    if (t == _i9javxao.CatalogueTaxonomy) {
      return _i9javxao.CatalogueTaxonomy.fromJson(data) as T;
    }
    if (t == _ipj1cdu8.IdentityConfiguration) {
      return _ipj1cdu8.IdentityConfiguration.fromJson(data) as T;
    }
    if (t == _i56x8vhj.AppRole) {
      return _i56x8vhj.AppRole.fromJson(data) as T;
    }
    if (t == _iczy18ft.AppUser) {
      return _iczy18ft.AppUser.fromJson(data) as T;
    }
    if (t == _iwk5wtch.AppUserRole) {
      return _iwk5wtch.AppUserRole.fromJson(data) as T;
    }
    if (t == _i0wynyev.LurniqoSessionInfo) {
      return _i0wynyev.LurniqoSessionInfo.fromJson(data) as T;
    }
    if (t == _isc.getType<_irpmza1e.AuditLog?>()) {
      return (data != null ? _irpmza1e.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iv49lmtf.CatalogueException?>()) {
      return (data != null ? _iv49lmtf.CatalogueException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i6xlne3j.CatalogueItem?>()) {
      return (data != null ? _i6xlne3j.CatalogueItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ic03xyo2.CatalogueItemInput?>()) {
      return (data != null ? _ic03xyo2.CatalogueItemInput.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1jnlt4g.CatalogueItemVersion?>()) {
      return (data != null
              ? _i1jnlt4g.CatalogueItemVersion.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iu5t0ys7.CataloguePage?>()) {
      return (data != null ? _iu5t0ys7.CataloguePage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8a1rbj8.CatalogueQuery?>()) {
      return (data != null ? _i8a1rbj8.CatalogueQuery.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9javxao.CatalogueTaxonomy?>()) {
      return (data != null ? _i9javxao.CatalogueTaxonomy.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ipj1cdu8.IdentityConfiguration?>()) {
      return (data != null
              ? _ipj1cdu8.IdentityConfiguration.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i56x8vhj.AppRole?>()) {
      return (data != null ? _i56x8vhj.AppRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iczy18ft.AppUser?>()) {
      return (data != null ? _iczy18ft.AppUser.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwk5wtch.AppUserRole?>()) {
      return (data != null ? _iwk5wtch.AppUserRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0wynyev.LurniqoSessionInfo?>()) {
      return (data != null ? _i0wynyev.LurniqoSessionInfo.fromJson(data) : null)
          as T;
    }
    if (t == List<_i6xlne3j.CatalogueItem>) {
      return (data as List)
              .map((e) => deserialize<_i6xlne3j.CatalogueItem>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _irpmza1e.AuditLog => 'AuditLog',
      _iv49lmtf.CatalogueException => 'CatalogueException',
      _i6xlne3j.CatalogueItem => 'CatalogueItem',
      _ic03xyo2.CatalogueItemInput => 'CatalogueItemInput',
      _i1jnlt4g.CatalogueItemVersion => 'CatalogueItemVersion',
      _iu5t0ys7.CataloguePage => 'CataloguePage',
      _i8a1rbj8.CatalogueQuery => 'CatalogueQuery',
      _i9javxao.CatalogueTaxonomy => 'CatalogueTaxonomy',
      _ipj1cdu8.IdentityConfiguration => 'IdentityConfiguration',
      _i56x8vhj.AppRole => 'AppRole',
      _iczy18ft.AppUser => 'AppUser',
      _iwk5wtch.AppUserRole => 'AppUserRole',
      _i0wynyev.LurniqoSessionInfo => 'LurniqoSessionInfo',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'lurniqo_server.',
        '',
      );
    }

    switch (data) {
      case _irpmza1e.AuditLog():
        return 'AuditLog';
      case _iv49lmtf.CatalogueException():
        return 'CatalogueException';
      case _i6xlne3j.CatalogueItem():
        return 'CatalogueItem';
      case _ic03xyo2.CatalogueItemInput():
        return 'CatalogueItemInput';
      case _i1jnlt4g.CatalogueItemVersion():
        return 'CatalogueItemVersion';
      case _iu5t0ys7.CataloguePage():
        return 'CataloguePage';
      case _i8a1rbj8.CatalogueQuery():
        return 'CatalogueQuery';
      case _i9javxao.CatalogueTaxonomy():
        return 'CatalogueTaxonomy';
      case _ipj1cdu8.IdentityConfiguration():
        return 'IdentityConfiguration';
      case _i56x8vhj.AppRole():
        return 'AppRole';
      case _iczy18ft.AppUser():
        return 'AppUser';
      case _iwk5wtch.AppUserRole():
        return 'AppUserRole';
      case _i0wynyev.LurniqoSessionInfo():
        return 'LurniqoSessionInfo';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_irpmza1e.AuditLog>(data['data']);
    }
    if (dataClassName == 'CatalogueException') {
      return deserialize<_iv49lmtf.CatalogueException>(data['data']);
    }
    if (dataClassName == 'CatalogueItem') {
      return deserialize<_i6xlne3j.CatalogueItem>(data['data']);
    }
    if (dataClassName == 'CatalogueItemInput') {
      return deserialize<_ic03xyo2.CatalogueItemInput>(data['data']);
    }
    if (dataClassName == 'CatalogueItemVersion') {
      return deserialize<_i1jnlt4g.CatalogueItemVersion>(data['data']);
    }
    if (dataClassName == 'CataloguePage') {
      return deserialize<_iu5t0ys7.CataloguePage>(data['data']);
    }
    if (dataClassName == 'CatalogueQuery') {
      return deserialize<_i8a1rbj8.CatalogueQuery>(data['data']);
    }
    if (dataClassName == 'CatalogueTaxonomy') {
      return deserialize<_i9javxao.CatalogueTaxonomy>(data['data']);
    }
    if (dataClassName == 'IdentityConfiguration') {
      return deserialize<_ipj1cdu8.IdentityConfiguration>(data['data']);
    }
    if (dataClassName == 'AppRole') {
      return deserialize<_i56x8vhj.AppRole>(data['data']);
    }
    if (dataClassName == 'AppUser') {
      return deserialize<_iczy18ft.AppUser>(data['data']);
    }
    if (dataClassName == 'AppUserRole') {
      return deserialize<_iwk5wtch.AppUserRole>(data['data']);
    }
    if (dataClassName == 'LurniqoSessionInfo') {
      return deserialize<_i0wynyev.LurniqoSessionInfo>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'lurniqo_server';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
