import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/widgets/status_pill.dart';
import '../application/catalogue_providers.dart';
import '../domain/catalogue_labels.dart';

/// Public detail for one published catalogue item.
class CatalogueDetailScreen extends ConsumerWidget {
  const CatalogueDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _parseId(itemId);
    if (id == null) {
      return _DetailScaffold(
        child: const _DetailState(
          leading: Icon(Icons.link_off),
          title: 'Invalid resource reference',
          message:
              'This catalogue link is malformed. Open the catalogue and '
              'choose a resource again.',
        ),
      );
    }

    final item = ref.watch(catalogueItemProvider(id));

    return _DetailScaffold(
      child: item.when(
        loading: () => const _DetailState(
          leading: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          title: 'Loading resource',
          message: 'Reading the published catalogue item…',
        ),
        error: (error, _) => _DetailState(
          leading: Icon(
            Icons.cloud_off,
            color: Theme.of(context).colorScheme.error,
          ),
          title: 'Resource unavailable',
          message: describeApiFailure(error),
          action: OutlinedButton.icon(
            onPressed: () => ref.invalidate(catalogueItemProvider(id)),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
        data: (item) => item == null
            ? const _DetailState(
                leading: Icon(Icons.search_off),
                title: 'Resource not available',
                message:
                    'This item is not published, was removed, or never '
                    'existed. Public catalogue responses only include '
                    'reviewer-approved resources.',
              )
            : _ItemBody(item: item),
      ),
    );
  }

  static UuidValue? _parseId(String value) {
    try {
      return UuidValue.withValidation(value);
    } on FormatException {
      return null;
    }
  }
}

class _DetailScaffold extends StatelessWidget {
  const _DetailScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(AppRoutes.catalogue),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to catalogue'),
                ),
              ),
              const SizedBox(height: 8),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemBody extends StatelessWidget {
  const _ItemBody({required this.item});

  final CatalogueItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(item.title, style: theme.textTheme.headlineSmall),
            ),
            const SizedBox(width: 12),
            const StatusPill(
              label: 'Published',
              color: Color(0xFF14915F),
              icon: Icons.verified_outlined,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          CatalogueLabels.price(item.pricePaise, item.currency),
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Version ${item.version} · ${item.language}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(label: item.board),
            _Tag(label: CatalogueLabels.qualification(item.qualification)),
            _Tag(label: CatalogueLabels.classLevel(item.classLevel)),
            if (item.stream != null) _Tag(label: item.stream!),
            _Tag(label: item.subject),
            _Tag(label: CatalogueLabels.humanize(item.resourceType)),
          ],
        ),
        const SizedBox(height: 20),
        Text(item.summary, style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              item.description,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Details', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _DetailRow(label: 'Board', value: item.board),
                _DetailRow(
                  label: 'Qualification',
                  value: CatalogueLabels.qualification(item.qualification),
                ),
                _DetailRow(
                  label: 'Class',
                  value: CatalogueLabels.classLevel(item.classLevel),
                ),
                if (item.stream != null)
                  _DetailRow(label: 'Stream', value: item.stream!),
                _DetailRow(label: 'Subject', value: item.subject),
                if (item.academicYear != null)
                  _DetailRow(label: 'Academic year', value: item.academicYear!),
                if (item.syllabusVersion != null)
                  _DetailRow(
                    label: 'Syllabus version',
                    value: item.syllabusVersion!,
                  ),
                if (item.chapter != null)
                  _DetailRow(label: 'Chapter', value: item.chapter!),
                if (item.topic != null)
                  _DetailRow(label: 'Topic', value: item.topic!),
                _DetailRow(
                  label: 'Resource type',
                  value: CatalogueLabels.humanize(item.resourceType),
                ),
                _DetailRow(label: 'Language', value: item.language),
                _DetailRow(
                  label: 'Published',
                  value: _formatDate(item.publishedAt ?? item.updatedAt),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: theme.textTheme.labelMedium),
    );
  }
}

class _DetailState extends StatelessWidget {
  const _DetailState({
    required this.leading,
    required this.title,
    required this.message,
    this.action,
  });

  final Widget leading;
  final String title;
  final String message;
  final Widget? action;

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
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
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
        ),
      ),
    );
  }
}
