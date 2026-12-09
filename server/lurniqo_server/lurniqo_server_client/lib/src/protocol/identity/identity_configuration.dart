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

/// Public identity-provider configuration for client login flows.
///
/// Contains only values suitable for a public client: issuer, endpoints, the
/// registered client id and supported scopes. Never contains a client secret.
abstract class IdentityConfiguration
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  IdentityConfiguration._({
    required this.configured,
    this.issuer,
    this.clientId,
    this.authorizationEndpoint,
    this.tokenEndpoint,
    this.userinfoEndpoint,
    required this.scopes,
    required this.pkceMethods,
    required this.providerReachable,
  });

  factory IdentityConfiguration({
    required bool configured,
    String? issuer,
    String? clientId,
    String? authorizationEndpoint,
    String? tokenEndpoint,
    String? userinfoEndpoint,
    required List<String> scopes,
    required List<String> pkceMethods,
    required bool providerReachable,
  }) = _IdentityConfigurationImpl;

  factory IdentityConfiguration.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return IdentityConfiguration(
      configured: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['configured'],
      ),
      issuer: jsonSerialization['issuer'] as String?,
      clientId: jsonSerialization['clientId'] as String?,
      authorizationEndpoint:
          jsonSerialization['authorizationEndpoint'] as String?,
      tokenEndpoint: jsonSerialization['tokenEndpoint'] as String?,
      userinfoEndpoint: jsonSerialization['userinfoEndpoint'] as String?,
      scopes: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['scopes'],
      ),
      pkceMethods: _ikl7b6e3.Protocol().deserialize<List<String>>(
        jsonSerialization['pkceMethods'],
      ),
      providerReachable: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['providerReachable'],
      ),
    );
  }

  /// False until an operator registers this deployment as a XyberIdentity
  /// client and sets XYBER_IDENTITY_CLIENT_ID.
  bool configured;

  String? issuer;

  String? clientId;

  String? authorizationEndpoint;

  String? tokenEndpoint;

  String? userinfoEndpoint;

  List<String> scopes;

  List<String> pkceMethods;

  /// True when the provider metadata could be fetched at request time.
  bool providerReachable;

  /// Returns a shallow copy of this [IdentityConfiguration]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  IdentityConfiguration copyWith({
    bool? configured,
    String? issuer,
    String? clientId,
    String? authorizationEndpoint,
    String? tokenEndpoint,
    String? userinfoEndpoint,
    List<String>? scopes,
    List<String>? pkceMethods,
    bool? providerReachable,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IdentityConfiguration',
      'configured': configured,
      if (issuer != null) 'issuer': issuer,
      if (clientId != null) 'clientId': clientId,
      if (authorizationEndpoint != null)
        'authorizationEndpoint': authorizationEndpoint,
      if (tokenEndpoint != null) 'tokenEndpoint': tokenEndpoint,
      if (userinfoEndpoint != null) 'userinfoEndpoint': userinfoEndpoint,
      'scopes': scopes.toJson(),
      'pkceMethods': pkceMethods.toJson(),
      'providerReachable': providerReachable,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IdentityConfiguration',
      'configured': configured,
      if (issuer != null) 'issuer': issuer,
      if (clientId != null) 'clientId': clientId,
      if (authorizationEndpoint != null)
        'authorizationEndpoint': authorizationEndpoint,
      if (tokenEndpoint != null) 'tokenEndpoint': tokenEndpoint,
      if (userinfoEndpoint != null) 'userinfoEndpoint': userinfoEndpoint,
      'scopes': scopes.toJson(),
      'pkceMethods': pkceMethods.toJson(),
      'providerReachable': providerReachable,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IdentityConfigurationImpl extends IdentityConfiguration {
  _IdentityConfigurationImpl({
    required bool configured,
    String? issuer,
    String? clientId,
    String? authorizationEndpoint,
    String? tokenEndpoint,
    String? userinfoEndpoint,
    required List<String> scopes,
    required List<String> pkceMethods,
    required bool providerReachable,
  }) : super._(
         configured: configured,
         issuer: issuer,
         clientId: clientId,
         authorizationEndpoint: authorizationEndpoint,
         tokenEndpoint: tokenEndpoint,
         userinfoEndpoint: userinfoEndpoint,
         scopes: scopes,
         pkceMethods: pkceMethods,
         providerReachable: providerReachable,
       );

  /// Returns a shallow copy of this [IdentityConfiguration]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  IdentityConfiguration copyWith({
    bool? configured,
    Object? issuer = _Undefined,
    Object? clientId = _Undefined,
    Object? authorizationEndpoint = _Undefined,
    Object? tokenEndpoint = _Undefined,
    Object? userinfoEndpoint = _Undefined,
    List<String>? scopes,
    List<String>? pkceMethods,
    bool? providerReachable,
  }) {
    return IdentityConfiguration(
      configured: configured ?? this.configured,
      issuer: issuer is String? ? issuer : this.issuer,
      clientId: clientId is String? ? clientId : this.clientId,
      authorizationEndpoint: authorizationEndpoint is String?
          ? authorizationEndpoint
          : this.authorizationEndpoint,
      tokenEndpoint: tokenEndpoint is String?
          ? tokenEndpoint
          : this.tokenEndpoint,
      userinfoEndpoint: userinfoEndpoint is String?
          ? userinfoEndpoint
          : this.userinfoEndpoint,
      scopes: scopes ?? this.scopes.map((e0) => e0).toList(),
      pkceMethods: pkceMethods ?? this.pkceMethods.map((e0) => e0).toList(),
      providerReachable: providerReachable ?? this.providerReachable,
    );
  }
}
