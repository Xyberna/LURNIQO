import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/widgets/status_pill.dart';
import '../application/identity_providers.dart';

/// Live backend and identity-provider status, sourced from the public
/// `identity.configuration` endpoint.
class IdentityStatusCard extends ConsumerWidget {
  const IdentityStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final configuration = ref.watch(identityConfigurationProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: configuration.when(
          loading: () => const _StatusBody(
            title: 'Contacting the LURNIQO server',
            leading: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            message: 'Reading public identity configuration…',
          ),
          error: (error, _) => _StatusBody(
            title: 'Backend unreachable',
            leading: Icon(Icons.cloud_off, color: theme.colorScheme.error),
            message: describeApiFailure(error),
            action: OutlinedButton.icon(
              onPressed: () => ref.invalidate(identityConfigurationProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ),
          data: (value) => _ConfigurationBody(configuration: value),
        ),
      ),
    );
  }
}

class _ConfigurationBody extends StatelessWidget {
  const _ConfigurationBody({required this.configuration});

  final IdentityConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final configured = configuration.configured;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.dns_outlined, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Server status', style: theme.textTheme.titleMedium),
            ),
            const StatusPill(
              label: 'Online',
              color: Color(0xFF14915F),
              icon: Icons.check_circle_outline,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusPill(
              label: configured
                  ? 'Identity configured'
                  : 'Registration pending',
              color: configured
                  ? const Color(0xFF14915F)
                  : const Color(0xFFB26A00),
              icon: configured
                  ? Icons.verified_user_outlined
                  : Icons.pending_outlined,
            ),
            StatusPill(
              label: configuration.providerReachable
                  ? 'Provider reachable'
                  : 'Provider unreachable',
              color: configuration.providerReachable
                  ? const Color(0xFF14915F)
                  : scheme.error,
              icon: configuration.providerReachable
                  ? Icons.wifi_tethering
                  : Icons.portable_wifi_off,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _DetailRow(
          label: 'Identity issuer',
          value: configuration.issuer ?? 'Not configured',
        ),
        _DetailRow(
          label: 'Client ID',
          value: configuration.clientId ?? 'Not registered',
        ),
        _DetailRow(label: 'Scopes', value: configuration.scopes.join(', ')),
        _DetailRow(
          label: 'PKCE',
          value: configuration.pkceMethods.isEmpty
              ? 'Not advertised'
              : configuration.pkceMethods.join(', '),
        ),
        if (!configured) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Sign-in is unavailable until an operator registers this '
              'deployment with XyberIdentity and sets the server-side client '
              'ID. LURNIQO never falls back to local passwords.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusBody extends StatelessWidget {
  const _StatusBody({
    required this.title,
    required this.leading,
    required this.message,
    this.action,
  });

  final String title;
  final Widget leading;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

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
            width: 118,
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
