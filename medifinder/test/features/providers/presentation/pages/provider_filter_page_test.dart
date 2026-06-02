import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/enums/provider_sort.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/presentation/pages/provider_filter_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  group('ProviderFilterPage', () {
    testWidgets(
      'apply without edits returns the initial facets and keeps query',
      (tester) async {
        ProviderFilter? result;
        const initial = ProviderFilter(
          query: 'ada',
          country: 'Germany',
          city: 'Berlin',
          categories: {ProviderCategory.neurology},
          kind: ProviderKind.organization,
          minRating: 4.0,
          sort: ProviderSort.nameAsc,
        );

        await _pumpHarness(
          tester,
          initial: initial,
          onResult: (r) => result = r,
        );
        await _openFilter(tester);
        await tester.tap(find.text(_Text.apply));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.query, 'ada');
        expect(result!.country, 'Germany');
        expect(result!.city, 'Berlin');
        expect(result!.categories, {ProviderCategory.neurology});
        expect(result!.kind, ProviderKind.organization);
        expect(result!.minRating, 4.0);
        expect(result!.sort, ProviderSort.nameAsc);
      },
    );

    testWidgets('clear removes facets and sort but preserves search query', (
      tester,
    ) async {
      ProviderFilter? result;
      const initial = ProviderFilter(
        query: 'skin',
        country: 'Türkiye',
        city: 'İstanbul',
        categories: {ProviderCategory.dermatology, ProviderCategory.cardiology},
        kind: ProviderKind.person,
        minRating: 4.5,
        sort: ProviderSort.ratingDesc,
      );

      await _pumpHarness(tester, initial: initial, onResult: (r) => result = r);
      await _openFilter(tester);
      await tester.tap(find.text(_Text.clear));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_Text.apply));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.query, 'skin');
      expect(result!.country, isNull);
      expect(result!.city, isNull);
      expect(result!.categories, isEmpty);
      expect(result!.kind, isNull);
      expect(result!.minRating, isNull);
      expect(result!.sort, ProviderSort.relevance);
    });

    testWidgets(
      'country change clears a city that belongs to the old country',
      (tester) async {
        ProviderFilter? result;
        const initial = ProviderFilter(
          query: 'hospital',
          country: 'Germany',
          city: 'Berlin',
        );

        await _pumpHarness(
          tester,
          initial: initial,
          onResult: (r) => result = r,
        );
        await _openFilter(tester);
        await _selectDropdownValue(
          tester,
          currentValueOrHint: 'Germany',
          nextValue: 'Türkiye',
        );
        await tester.tap(find.text(_Text.apply));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.query, 'hospital');
        expect(result!.country, 'Türkiye');
        expect(result!.city, isNull);
      },
    );

    testWidgets('selecting chips builds a typed filter result', (tester) async {
      ProviderFilter? result;
      const initial = ProviderFilter(query: 'follow');

      await _pumpHarness(tester, initial: initial, onResult: (r) => result = r);
      await _openFilter(tester);

      await tester.tap(find.text(_Text.doctors));
      await tester.pumpAndSettle();

      await _scrollUntilText(tester, _Text.dermatology);
      await tester.tap(find.text(_Text.dermatology));
      await tester.pumpAndSettle();

      await _scrollUntilText(tester, _Text.ratingPlus);
      await tester.tap(find.text(_Text.ratingPlus).last);
      await tester.pumpAndSettle();

      await _scrollUntilText(tester, _Text.ratingSort);
      await tester.tap(find.text(_Text.ratingSort));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_Text.apply));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.query, 'follow');
      expect(result!.kind, ProviderKind.person);
      expect(result!.categories, {ProviderCategory.dermatology});
      expect(result!.minRating, 4.5);
      expect(result!.sort, ProviderSort.ratingDesc);
    });
  });
}

Future<void> _pumpHarness(
  WidgetTester tester, {
  required ProviderFilter initial,
  required ValueChanged<ProviderFilter?> onResult,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: _FilterHarness(initial: initial, onResult: onResult),
    ),
  );
  await _pumpUntilFound(tester, find.text(_FilterHarness.openButtonLabel));
}

Future<void> _openFilter(WidgetTester tester) async {
  await tester.tap(find.text(_FilterHarness.openButtonLabel));
  await tester.pumpAndSettle();
}

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 20,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  await tester.pumpAndSettle();
}

Future<void> _selectDropdownValue(
  WidgetTester tester, {
  required String currentValueOrHint,
  required String nextValue,
}) async {
  await tester.tap(find.text(currentValueOrHint).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(nextValue).last);
  await tester.pumpAndSettle();
}

Future<void> _scrollUntilText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isNotEmpty) return;
  for (var i = 0; i < 8; i++) {
    await tester.drag(find.byType(ListView), const Offset(0, -220));
    await tester.pumpAndSettle();
    if (finder.evaluate().isNotEmpty) return;
  }
}

class _FilterHarness extends StatelessWidget {
  const _FilterHarness({required this.initial, required this.onResult});

  static const openButtonLabel = 'open-filter';

  final ProviderFilter initial;
  final ValueChanged<ProviderFilter?> onResult;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            final result = await Navigator.of(context).push<ProviderFilter>(
              MaterialPageRoute(
                builder: (_) => ProviderFilterPage(initialFilter: initial),
              ),
            );
            onResult(result);
          },
          child: const Text(openButtonLabel),
        ),
      ),
    );
  }
}

abstract final class _Text {
  const _Text._();

  static const apply = 'common.apply';
  static const clear = 'common.clear';
  static const doctors = 'list.kindDoctors';
  static const dermatology = 'category.dermatology';
  static const ratingPlus = 'filter.ratingPlus';
  static const ratingSort = 'filter.sortRating';
}
