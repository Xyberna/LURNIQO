import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../../core/networking/serverpod_client.dart';
import '../data/identity_gateway.dart';

/// Identity data source used by the presentation layer.
final identityGatewayProvider = Provider<IdentityGateway>((ref) {
  return ServerpodIdentityGateway(ref.watch(serverpodClientProvider));
});

/// Public login metadata and provider reachability.
///
/// This endpoint is public on the backend, so it also serves as the app's
/// real backend connectivity check.
final identityConfigurationProvider = FutureProvider<IdentityConfiguration>((
  ref,
) {
  return ref.watch(identityGatewayProvider).configuration();
});

/// The signed-in local profile, or `null` when no access token is held.
///
/// A rejected token is treated as a signed-out session and cleared locally.
final sessionProvider = FutureProvider<LurniqoSessionInfo?>((ref) async {
  final tokens = ref.watch(sessionTokenStoreProvider);
  if (!tokens.hasToken) return null;

  try {
    return await ref.watch(identityGatewayProvider).me();
  } on ServerpodClientUnauthorized {
    tokens.clear();
    return null;
  }
});

/// Signs the current session out locally.
///
/// Token revocation against XyberIdentity is added with the login flow; the
/// access token is short-lived and the backend re-verifies it on every call.
void signOut(WidgetRef ref) {
  ref.read(sessionTokenStoreProvider).clear();
  ref.invalidate(sessionProvider);
}
