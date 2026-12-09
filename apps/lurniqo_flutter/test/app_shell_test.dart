import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lurniqo_flutter/app/app.dart';
import 'package:lurniqo_flutter/core/networking/serverpod_client.dart';
import 'package:lurniqo_flutter/core/storage/session_token_store.dart';
import 'package:lurniqo_flutter/features/identity/application/identity_providers.dart';
import 'package:lurniqo_flutter/features/identity/data/identity_gateway.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

class _FakeIdentityGateway implements IdentityGateway {
  _FakeIdentityGateway({required this.configurationValue, this.session});

  final IdentityConfiguration configurationValue;
  final LurniqoSessionInfo? session;

  @override
  Future<IdentityConfiguration> configuration() async => configurationValue;

  @override
  Future<LurniqoSessionInfo> me() async {
    final value = session;
    if (value == null) throw StateError('No session configured for this test.');
    return value;
  }
}

IdentityConfiguration _configuration({required bool configured}) {
  return IdentityConfiguration(
    configured: configured,
    issuer: 'https://identity.test',
    clientId: configured ? 'lurniqo-mobile' : null,
    authorizationEndpoint: 'https://identity.test/authorize',
    tokenEndpoint: 'https://identity.test/token',
    userinfoEndpoint: 'https://identity.test/userinfo',
    scopes: const ['openid', 'profile', 'email'],
    pkceMethods: const ['S256'],
    providerReachable: true,
  );
}

LurniqoSessionInfo _sessionInfo() {
  return LurniqoSessionInfo(
    userId: '0190e8a0-0000-7000-8000-000000000001',
    displayName: 'Ada Learner',
    email: 'ada@example.test',
    emailVerified: true,
    status: 'active',
    roles: const ['student'],
    permissions: const ['catalogue.read', 'learning.read.own'],
    identityConfigured: true,
  );
}

void main() {
  testWidgets('shows live backend status on the discover screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          identityGatewayProvider.overrideWithValue(
            _FakeIdentityGateway(
              configurationValue: _configuration(configured: false),
            ),
          ),
        ],
        child: const LurniqoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LURNIQO'), findsWidgets);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Registration pending'), findsOneWidget);
    expect(find.text('Provider reachable'), findsOneWidget);
    expect(find.text('https://identity.test'), findsOneWidget);
  });

  testWidgets('explains that sign-in is unavailable when unconfigured', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          identityGatewayProvider.overrideWithValue(
            _FakeIdentityGateway(
              configurationValue: _configuration(configured: false),
            ),
          ),
        ],
        child: const LurniqoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('You are browsing as a guest'), findsOneWidget);
    expect(find.text('Sign-in not configured'), findsOneWidget);
    expect(
      find.textContaining('has not been registered as a client'),
      findsOneWidget,
    );
  });

  testWidgets('renders the backend session and server-side roles', (
    tester,
  ) async {
    final store = SessionTokenStore()..token = 'test-token';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionTokenStoreProvider.overrideWithValue(store),
          identityGatewayProvider.overrideWithValue(
            _FakeIdentityGateway(
              configurationValue: _configuration(configured: true),
              session: _sessionInfo(),
            ),
          ),
        ],
        child: const LurniqoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('Ada Learner'), findsOneWidget);
    expect(find.text('ada@example.test'), findsOneWidget);
    expect(find.text('student'), findsOneWidget);
    expect(find.textContaining('2 server-side permissions'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('signing out clears the bearer token', (tester) async {
    final store = SessionTokenStore()..token = 'test-token';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionTokenStoreProvider.overrideWithValue(store),
          identityGatewayProvider.overrideWithValue(
            _FakeIdentityGateway(
              configurationValue: _configuration(configured: true),
              session: _sessionInfo(),
            ),
          ),
        ],
        child: const LurniqoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(store.hasToken, isFalse);
    expect(find.text('You are browsing as a guest'), findsOneWidget);
  });
}
