import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/networking/serverpod_client.dart';
import '../../../core/widgets/lurniqo_logo.dart';
import '../../identity/presentation/identity_status_card.dart';

/// Landing surface. Everything shown here is either static brand copy or live
/// data from the backend.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final config = ref.watch(appConfigProvider);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            children: [
              const _BrandHeader(),
              const SizedBox(height: 24),
              Text(
                'Learn deeply. Teach confidently. Trade fairly.',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'LURNIQO is an educational marketplace from XYBERNA. '
                'Identity, purchases and access are enforced by a self-hosted '
                'Dart backend, not by the client.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              const IdentityStatusCard(),
              const SizedBox(height: 20),
              const _FoundationsCard(),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.hub_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'This client',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        config.apiBaseUrl.toString(),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Configure with --dart-define=LURNIQO_API_URL=... '
                        'for builds that connect to a different tailnet host.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LurniqoColors.navy, Color(0xFF0047A5)],
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const LurniqoLogo(size: 56),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LURNIQO',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'by XYBERNA',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: LurniqoColors.cyan,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundationsCard extends StatelessWidget {
  const _FoundationsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const items = [
      (
        Icons.verified_user_outlined,
        'Identity first',
        'XyberIdentity is the only sign-in source. No local passwords.',
      ),
      (
        Icons.storage_outlined,
        'Self-hosted',
        'PostgreSQL and the Dart backend stay on the operator\'s server.',
      ),
      (
        Icons.gavel_outlined,
        'Server-enforced rules',
        'Roles, prices and ownership are decided by the backend.',
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Foundations', style: theme.textTheme.titleMedium),
            const SizedBox(height: 14),
            for (final (icon, title, body) in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: theme.colorScheme.secondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
