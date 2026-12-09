import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/widgets/status_pill.dart';
import '../../identity/application/identity_providers.dart';

/// Account surface. Reads the authenticated profile from the backend and shows
/// the real server-side roles and permissions for this session.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            children: [
              Text('Account', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Your LURNIQO profile is created from a verified XyberIdentity '
                'subject. There is no local password.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              session.when(
                loading: () => const _LoadingCard(),
                error: (error, _) => _ErrorCard(
                  message: describeApiFailure(error),
                  onRetry: () => ref.invalidate(sessionProvider),
                ),
                data: (value) => value == null
                    ? const _SignedOutCard()
                    : _SignedInCard(session: value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(width: 14),
            Expanded(child: Text('Loading your session…')),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: 10),
                Text('Session unavailable', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            Text(message, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedOutCard extends ConsumerWidget {
  const _SignedOutCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final configuration = ref.watch(identityConfigurationProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_circle_outlined,
                  size: 34,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You are browsing as a guest',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Sign in to enrol, purchase and keep your learning library.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            configuration.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(
                describeApiFailure(error),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              data: (value) => _SignInAvailability(configuration: value),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignInAvailability extends StatelessWidget {
  const _SignInAvailability({required this.configuration});

  final IdentityConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!configuration.configured) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StatusPill(
              label: 'Sign-in not configured',
              color: Color(0xFFB26A00),
              icon: Icons.pending_outlined,
            ),
            const SizedBox(height: 12),
            Text(
              configuration.providerReachable
                  ? 'XyberIdentity is reachable, but this deployment has not '
                        'been registered as a client. An operator must register '
                        'the redirect URI and set the server-side client ID '
                        'before sign-in can be enabled.'
                  : 'XyberIdentity is not reachable from the server. Sign-in '
                        'cannot be offered until the provider is available.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusPill(
          label: 'Provider ready',
          color: Color(0xFF14915F),
          icon: Icons.verified_user_outlined,
        ),
        const SizedBox(height: 12),
        Text(
          'Client ${configuration.clientId ?? '(missing)'} is configured. '
          'The browser handoff is enabled together with the platform redirect '
          'registration.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SignedInCard extends ConsumerWidget {
  const _SignedInCard({required this.session});

  final LurniqoSessionInfo session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final displayName = session.displayName?.trim();
    final initials = _initials(displayName ?? session.email ?? session.userId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    initials,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName?.isNotEmpty == true
                            ? displayName!
                            : 'LURNIQO member',
                        style: theme.textTheme.titleLarge,
                      ),
                      if (session.email != null) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                session.email!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (session.emailVerified) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: theme.colorScheme.secondary,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const StatusPill(
                  label: 'Active',
                  color: Color(0xFF14915F),
                  icon: Icons.check_circle_outline,
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('Roles', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (session.roles.isEmpty)
              Text(
                'No roles assigned',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role in session.roles)
                    Chip(
                      label: Text(role.replaceAll('_', ' ')),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                ],
              ),
            const SizedBox(height: 20),
            Text('Effective permissions', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(
              '${session.permissions.length} server-side permissions are '
              'granted to this session. The client cannot add to this set.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _MetadataRow(label: 'User ID', value: session.userId),
            _MetadataRow(
              label: 'Status',
              value: session.status.replaceAll('_', ' '),
            ),
            if (session.tokenExpiresAt != null)
              _MetadataRow(
                label: 'Token expires',
                value: session.tokenExpiresAt!.toLocal().toString(),
              ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => signOut(ref),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }

  static String _initials(String value) {
    final words = value
        .trim()
        .split(RegExp(r'[\s@._-]+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) return 'L';
    if (words.length == 1) {
      return words.first.characters.take(2).toString().toUpperCase();
    }
    return (words.first.characters.first + words.last.characters.first)
        .toUpperCase();
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 106,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
