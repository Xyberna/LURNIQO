import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lurniqo_flutter/features/catalogue/application/catalogue_providers.dart';
import 'package:lurniqo_flutter/features/catalogue/data/catalogue_gateway.dart';
import 'package:lurniqo_flutter/features/catalogue/presentation/catalogue_detail_screen.dart';
import 'package:lurniqo_flutter/features/catalogue/presentation/catalogue_screen.dart';
import 'package:lurniqo_server_client/lurniqo_server_client.dart';

class _FakeCatalogueGateway implements CatalogueGateway {
  _FakeCatalogueGateway({
    required this.items,
    this.failList = false,
    this.singleItem,
  });

  final List<CatalogueItem> items;
  final bool failList;
  final CatalogueItem? singleItem;

  CatalogueQuery? lastQuery;

  @override
  Future<CatalogueTaxonomy> taxonomy() async => _taxonomy;

  @override
  Future<CataloguePage> list(CatalogueQuery query) async {
    lastQuery = query;
    if (failList) throw Exception('network down');
    return CataloguePage(
      items: items,
      total: items.length,
      limit: query.limit ?? 12,
      offset: query.offset ?? 0,
      hasMore: false,
    );
  }

  @override
  Future<CatalogueItem?> get(UuidValue id) async => singleItem;
}

final _taxonomy = CatalogueTaxonomy(
  boards: const ['CBSE', 'ICSE', 'ISC'],
  qualifications: const ['primary', 'middle', 'secondary', 'senior_secondary'],
  classLevels: List.generate(12, (i) => i + 1),
  streams: const ['Science', 'Commerce', 'Humanities'],
  subjects: const ['Mathematics', 'Physics'],
  resourceTypes: const ['notes', 'mock_tests'],
  languages: const ['English', 'Hindi'],
  statuses: const ['draft', 'published'],
  sortOptions: const ['recent', 'title', 'price_asc', 'price_desc'],
);

CatalogueItem _item({
  String title = 'Algebra Foundations',
  String board = 'CBSE',
  int classLevel = 10,
  String subject = 'Mathematics',
  int pricePaise = 49900,
}) {
  final now = DateTime.utc(2026, 12, 7, 10);
  return CatalogueItem(
    title: title,
    summary: 'A structured guide to algebraic identities and practice.',
    description:
        'This resource covers variables, expressions, identities and worked '
        'questions for class 10.',
    board: board,
    qualification: 'secondary',
    classLevel: classLevel,
    subject: subject,
    resourceType: 'notes',
    language: 'English',
    status: 'published',
    pricePaise: pricePaise,
    currency: 'INR',
    version: 1,
    publishedAt: now,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _wrap(Widget child, CatalogueGateway gateway) {
  return ProviderScope(
    overrides: [catalogueGatewayProvider.overrideWithValue(gateway)],
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('renders published items with price and taxonomy tags', (
    tester,
  ) async {
    final gateway = _FakeCatalogueGateway(items: [_item()]);

    await tester.pumpWidget(_wrap(const CatalogueScreen(), gateway));
    await tester.pumpAndSettle();

    expect(find.text('Algebra Foundations'), findsOneWidget);
    expect(find.text('₹499'), findsOneWidget);
    expect(find.text('CBSE'), findsOneWidget);
    expect(find.text('Class 10'), findsOneWidget);
    expect(find.text('Showing 1–1 of 1 published resource'), findsOneWidget);
  });

  testWidgets('shows an honest empty state when nothing is published', (
    tester,
  ) async {
    final gateway = _FakeCatalogueGateway(items: []);

    await tester.pumpWidget(_wrap(const CatalogueScreen(), gateway));
    await tester.pumpAndSettle();

    expect(find.text('No matching resources'), findsOneWidget);
    expect(find.textContaining('Nothing published matches'), findsOneWidget);
  });

  testWidgets('shows an error state when the list call fails', (tester) async {
    final gateway = _FakeCatalogueGateway(items: [], failList: true);

    await tester.pumpWidget(_wrap(const CatalogueScreen(), gateway));
    await tester.pumpAndSettle();

    expect(find.text('Catalogue unavailable'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Retry'), findsOneWidget);
  });

  testWidgets('submits the search term to the gateway query', (tester) async {
    final gateway = _FakeCatalogueGateway(items: [_item()]);

    await tester.pumpWidget(_wrap(const CatalogueScreen(), gateway));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '  algebra  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    expect(gateway.lastQuery?.search, 'algebra');
  });

  testWidgets('renders a published item detail', (tester) async {
    final item = _item();
    final gateway = _FakeCatalogueGateway(items: [item], singleItem: item);

    await tester.pumpWidget(
      _wrap(CatalogueDetailScreen(itemId: item.id.uuid), gateway),
    );
    await tester.pumpAndSettle();

    expect(find.text('Algebra Foundations'), findsOneWidget);
    expect(find.text('Published'), findsWidgets);
    expect(find.textContaining('variables, expressions'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
  });

  testWidgets('explains when a detail is not publicly available', (
    tester,
  ) async {
    final item = _item();
    final gateway = _FakeCatalogueGateway(items: [item]);

    await tester.pumpWidget(
      _wrap(CatalogueDetailScreen(itemId: item.id.uuid), gateway),
    );
    await tester.pumpAndSettle();

    expect(find.text('Resource not available'), findsOneWidget);
  });

  testWidgets('rejects a malformed detail id without calling the gateway', (
    tester,
  ) async {
    final gateway = _FakeCatalogueGateway(items: []);

    await tester.pumpWidget(
      _wrap(const CatalogueDetailScreen(itemId: 'not-a-uuid'), gateway),
    );
    await tester.pumpAndSettle();

    expect(find.text('Invalid resource reference'), findsOneWidget);
    expect(gateway.lastQuery, isNull);
  });
}
