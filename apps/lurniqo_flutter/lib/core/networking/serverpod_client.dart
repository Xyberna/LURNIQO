import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../app/config/app_config.dart';
import '../storage/session_token_store.dart';

/// Loaded once per application start from `--dart-define` values.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// The single bearer-token holder shared by every API call.
final sessionTokenStoreProvider = Provider<SessionTokenStore>((ref) {
  final store = SessionTokenStore();
  ref.onDispose(store.clear);
  return store;
});

/// The generated Serverpod client for this session.
final serverpodClientProvider = Provider<Client>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokens = ref.watch(sessionTokenStoreProvider);

  final client = Client(config.apiBaseUrl.toString());
  client.authKeyProvider = tokens;
  ref.onDispose(client.close);
  return client;
});
