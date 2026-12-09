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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:lurniqo_server_client/src/protocol/catalogue/catalogue_item.dart'
    as _i0zqvapd;
import 'package:lurniqo_server_client/src/protocol/catalogue/catalogue_item_input.dart'
    as _iq7pasyb;
import 'package:lurniqo_server_client/src/protocol/catalogue/catalogue_page.dart'
    as _iml2316k;
import 'package:lurniqo_server_client/src/protocol/catalogue/catalogue_query.dart'
    as _ixypmsc1;
import 'package:lurniqo_server_client/src/protocol/catalogue/catalogue_taxonomy.dart'
    as _ikbjv56g;
import 'package:lurniqo_server_client/src/protocol/identity/identity_configuration.dart'
    as _ia2ped8t;
import 'package:lurniqo_server_client/src/protocol/users/session_info.dart'
    as _iu7tmblr;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Public, read-only catalogue surface.
///
/// Only published items are reachable here. Drafts and review outcomes are
/// never included in public pages or detail responses.
/// {@category Endpoint}
class EndpointCatalogue extends _isc.EndpointRef {
  EndpointCatalogue(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'catalogue';

  _ida.Future<_ikbjv56g.CatalogueTaxonomy> taxonomy() =>
      caller.callServerEndpoint<_ikbjv56g.CatalogueTaxonomy>(
        'catalogue',
        'taxonomy',
        {},
      );

  _ida.Future<_iml2316k.CataloguePage> list(_ixypmsc1.CatalogueQuery query) =>
      caller.callServerEndpoint<_iml2316k.CataloguePage>(
        'catalogue',
        'list',
        {'query': query},
      );

  _ida.Future<_i0zqvapd.CatalogueItem?> get(_isc.UuidValue id) =>
      caller.callServerEndpoint<_i0zqvapd.CatalogueItem?>(
        'catalogue',
        'get',
        {'id': id},
      );
}

/// Reviewer and moderator surface for catalogue submissions.
///
/// The endpoint checks permission scopes before delegating to the service. A
/// seller can never approve their own item because the seller endpoints simply
/// do not expose review decisions.
/// {@category Endpoint}
class EndpointReviewCatalogue extends _isc.EndpointRef {
  EndpointReviewCatalogue(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'reviewCatalogue';

  _ida.Future<_iml2316k.CataloguePage> queue({
    int? limit,
    int? offset,
  }) => caller.callServerEndpoint<_iml2316k.CataloguePage>(
    'reviewCatalogue',
    'queue',
    {
      'limit': limit,
      'offset': offset,
    },
  );

  _ida.Future<_i0zqvapd.CatalogueItem> publish(_isc.UuidValue id) =>
      caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
        'reviewCatalogue',
        'publish',
        {'id': id},
      );

  _ida.Future<_i0zqvapd.CatalogueItem> requestChanges(
    _isc.UuidValue id,
    String reason,
  ) => caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
    'reviewCatalogue',
    'requestChanges',
    {
      'id': id,
      'reason': reason,
    },
  );

  _ida.Future<_i0zqvapd.CatalogueItem> reject(
    _isc.UuidValue id,
    String reason,
  ) => caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
    'reviewCatalogue',
    'reject',
    {
      'id': id,
      'reason': reason,
    },
  );

  _ida.Future<_i0zqvapd.CatalogueItem> unpublish(
    _isc.UuidValue id,
    String? reason,
  ) => caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
    'reviewCatalogue',
    'unpublish',
    {
      'id': id,
      'reason': reason,
    },
  );
}

/// Authenticated authoring surface for sellers, contributors and the platform.
/// {@category Endpoint}
class EndpointSellerCatalogue extends _isc.EndpointRef {
  EndpointSellerCatalogue(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'sellerCatalogue';

  _ida.Future<_iml2316k.CataloguePage> myItems({
    String? status,
    int? limit,
    int? offset,
  }) => caller.callServerEndpoint<_iml2316k.CataloguePage>(
    'sellerCatalogue',
    'myItems',
    {
      'status': status,
      'limit': limit,
      'offset': offset,
    },
  );

  _ida.Future<_i0zqvapd.CatalogueItem> createDraft(
    _iq7pasyb.CatalogueItemInput input,
  ) => caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
    'sellerCatalogue',
    'createDraft',
    {'input': input},
  );

  _ida.Future<_i0zqvapd.CatalogueItem> updateDraft(
    _isc.UuidValue id,
    _iq7pasyb.CatalogueItemInput input,
  ) => caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
    'sellerCatalogue',
    'updateDraft',
    {
      'id': id,
      'input': input,
    },
  );

  _ida.Future<_i0zqvapd.CatalogueItem> submit(_isc.UuidValue id) =>
      caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
        'sellerCatalogue',
        'submit',
        {'id': id},
      );

  _ida.Future<_i0zqvapd.CatalogueItem> withdraw(_isc.UuidValue id) =>
      caller.callServerEndpoint<_i0zqvapd.CatalogueItem>(
        'sellerCatalogue',
        'withdraw',
        {'id': id},
      );
}

/// Public metadata the Flutter client needs to start an OIDC PKCE login.
///
/// This endpoint exposes no secret. It deliberately returns configuration even
/// when the deployment has not registered a client yet, with `configured:
/// false`, so the app can render an honest "identity not configured" state
/// instead of failing with a network error.
/// {@category Endpoint}
class EndpointIdentity extends _isc.EndpointRef {
  EndpointIdentity(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'identity';

  _ida.Future<_ia2ped8t.IdentityConfiguration> configuration() =>
      caller.callServerEndpoint<_ia2ped8t.IdentityConfiguration>(
        'identity',
        'configuration',
        {},
      );
}

/// Authenticated session information for the signed-in caller.
/// {@category Endpoint}
class EndpointSession extends _isc.EndpointRef {
  EndpointSession(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'session';

  _ida.Future<_iu7tmblr.LurniqoSessionInfo> me() =>
      caller.callServerEndpoint<_iu7tmblr.LurniqoSessionInfo>(
        'session',
        'me',
        {},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointCatalogue catalogue = EndpointCatalogue(this);

  late final EndpointReviewCatalogue reviewCatalogue = EndpointReviewCatalogue(
    this,
  );

  late final EndpointSellerCatalogue sellerCatalogue = EndpointSellerCatalogue(
    this,
  );

  late final EndpointIdentity identity = EndpointIdentity(this);

  late final EndpointSession session = EndpointSession(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'catalogue': catalogue,
    'reviewCatalogue': reviewCatalogue,
    'sellerCatalogue': sellerCatalogue,
    'identity': identity,
    'session': session,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
