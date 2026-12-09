import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/errors/api_failure.dart';
import '../application/catalogue_providers.dart';
import '../domain/catalogue_labels.dart';

/// Public catalogue discovery: server-side search, taxonomy filters, sorting
/// and pagination over published items only.
class CatalogueScreen extends ConsumerStatefulWidget {
  const CatalogueScreen({super.key});

  @override
  ConsumerState<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends ConsumerState<CatalogueScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(catalogueFilterProvider).search ?? '',
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch() {
    ref
        .read(catalogueFilterProvider.notifier)
        .setSearch(_searchController.text);
    FocusScope.of(context).unfocus();
  }

  void _clearFilters() {
    _searchController.clear();
    ref.read(catalogueFilterProvider.notifier).clearFilters();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filter = ref.watch(catalogueFilterProvider);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            children: [
              Text('Catalogue', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Search published educational resources by board, class, '
                'stream and subject. Only reviewer-approved items appear here.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _SearchBar(
                controller: _searchController,
                onSubmit: _submitSearch,
                onClear: () {
                  _searchController.clear();
                  ref.read(catalogueFilterProvider.notifier).setSearch(null);
                },
              ),
              const SizedBox(height: 14),
              _FilterPanel(
                filter: filter,
                onClear: filter.hasFilters ? _clearFilters : null,
              ),
              const SizedBox(height: 20),
              const _Results(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onSubmit,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
      decoration: InputDecoration(
        hintText: 'Search titles, topics and subjects',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Clear search',
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilledButton(
                onPressed: onSubmit,
                child: const Text('Search'),
              ),
            ),
          ],
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true,
      ),
    );
  }
}

class _FilterPanel extends ConsumerWidget {
  const _FilterPanel({required this.filter, required this.onClear});

  final CatalogueFilter filter;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final taxonomy = ref.watch(catalogueTaxonomyProvider);
    final controller = ref.read(catalogueFilterProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: taxonomy.when(
          loading: () => const Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
              SizedBox(width: 12),
              Text('Loading filters…'),
            ],
          ),
          error: (error, _) => Row(
            children: [
              Icon(Icons.filter_alt_off, color: theme.colorScheme.error),
              const SizedBox(width: 10),
              Expanded(child: Text(describeApiFailure(error))),
              TextButton(
                onPressed: () => ref.invalidate(catalogueTaxonomyProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
          data: (taxonomy) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.tune, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('Filters', style: theme.textTheme.titleSmall),
                  const Spacer(),
                  if (onClear != null)
                    TextButton.icon(
                      onPressed: onClear,
                      icon: const Icon(Icons.filter_alt_off, size: 18),
                      label: const Text('Clear'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StringFilter(
                    label: 'Board',
                    allLabel: 'All boards',
                    value: filter.board,
                    options: taxonomy.boards,
                    onChanged: controller.setBoard,
                  ),
                  _StringFilter(
                    label: 'Qualification',
                    allLabel: 'All qualifications',
                    value: filter.qualification,
                    options: taxonomy.qualifications,
                    display: CatalogueLabels.qualification,
                    onChanged: controller.setQualification,
                  ),
                  _ClassFilter(
                    value: filter.classLevel,
                    options: taxonomy.classLevels,
                    onChanged: controller.setClassLevel,
                  ),
                  _StringFilter(
                    label: 'Stream',
                    allLabel: 'All streams',
                    value: filter.stream,
                    options: taxonomy.streams,
                    onChanged: controller.setStream,
                  ),
                  _StringFilter(
                    label: 'Subject',
                    allLabel: 'All subjects',
                    value: filter.subject,
                    options: taxonomy.subjects,
                    onChanged: controller.setSubject,
                  ),
                  _StringFilter(
                    label: 'Resource type',
                    allLabel: 'All resource types',
                    value: filter.resourceType,
                    options: taxonomy.resourceTypes,
                    display: CatalogueLabels.humanize,
                    onChanged: controller.setResourceType,
                  ),
                  _StringFilter(
                    label: 'Language',
                    allLabel: 'All languages',
                    value: filter.language,
                    options: taxonomy.languages,
                    onChanged: controller.setLanguage,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Sort', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              _SortChooser(value: filter.sort, onChanged: controller.setSort),
            ],
          ),
        ),
      ),
    );
  }
}

const _sortLabels = <String, String>{
  'recent': 'Newest first',
  'title': 'Title A–Z',
  'price_asc': 'Price: low to high',
  'price_desc': 'Price: high to low',
};

class _SortChooser extends StatelessWidget {
  const _SortChooser({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final entry in _sortLabels.entries)
          ChoiceChip(
            label: Text(entry.value),
            selected: value == entry.key,
            onSelected: (_) => onChanged(entry.key),
          ),
      ],
    );
  }
}

class _StringFilter extends StatelessWidget {
  const _StringFilter({
    required this.label,
    required this.allLabel,
    required this.value,
    required this.options,
    required this.onChanged,
    this.display,
  });

  final String label;
  final String allLabel;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final String Function(String)? display;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String?>(
            value: value,
            isExpanded: true,
            isDense: true,
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(allLabel, overflow: TextOverflow.ellipsis),
              ),
              for (final option in options)
                DropdownMenuItem<String?>(
                  value: option,
                  child: Text(
                    display?.call(option) ?? option,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class _ClassFilter extends StatelessWidget {
  const _ClassFilter({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final int? value;
  final List<int> options;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Class',
          isDense: true,
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            value: value,
            isExpanded: true,
            isDense: true,
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All classes'),
              ),
              for (final level in options)
                DropdownMenuItem<int?>(
                  value: level,
                  child: Text(CatalogueLabels.classLevel(level)),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(cataloguePageProvider);

    return page.when(
      loading: () => const _StateCard(
        leading: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
        title: 'Loading catalogue',
        message: 'Searching published resources on the LURNIQO server…',
      ),
      error: (error, _) => _StateCard(
        leading: Icon(
          Icons.cloud_off,
          color: Theme.of(context).colorScheme.error,
        ),
        title: 'Catalogue unavailable',
        message: describeApiFailure(error),
        action: OutlinedButton.icon(
          onPressed: () => ref.invalidate(cataloguePageProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ),
      data: (page) => page.items.isEmpty
          ? const _StateCard(
              leading: Icon(Icons.search_off),
              title: 'No matching resources',
              message:
                  'Nothing published matches these filters yet. Try a broader '
                  'board, class or subject.',
            )
          : _ResultList(page: page),
    );
  }
}

class _ResultList extends ConsumerWidget {
  const _ResultList({required this.page});

  final CataloguePage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filter = ref.watch(catalogueFilterProvider);
    final controller = ref.read(catalogueFilterProvider.notifier);
    final start = page.items.isEmpty ? 0 : page.offset + 1;
    final end = page.offset + page.items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Showing $start–$end of ${page.total} published '
          '${page.total == 1 ? 'resource' : 'resources'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final item in page.items) ...[
          _CatalogueCard(item: item),
          const SizedBox(height: 12),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: filter.offset > 0 ? controller.previousPage : null,
              icon: const Icon(Icons.chevron_left),
              label: const Text('Previous'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: page.hasMore ? controller.nextPage : null,
              icon: const Icon(Icons.chevron_right),
              label: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }
}

class _CatalogueCard extends StatelessWidget {
  const _CatalogueCard({required this.item});

  final CatalogueItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(AppRoutes.catalogueItemPath(item.id.uuid)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(item.title, style: theme.textTheme.titleMedium),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    CatalogueLabels.price(item.pricePaise, item.currency),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaTag(label: item.board),
                  _MetaTag(label: CatalogueLabels.classLevel(item.classLevel)),
                  if (item.stream != null) _MetaTag(label: item.stream!),
                  _MetaTag(label: item.subject),
                  _MetaTag(label: CatalogueLabels.humanize(item.resourceType)),
                  _MetaTag(label: item.language),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () =>
                      context.go(AppRoutes.catalogueItemPath(item.id.uuid)),
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('View resource'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: theme.textTheme.labelSmall),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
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
