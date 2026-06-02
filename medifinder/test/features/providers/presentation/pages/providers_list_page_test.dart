import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/domain/usecases/get_providers.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';
import 'package:medifinder/features/providers/presentation/pages/providers_list_page.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_card_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('ProvidersListPage', () {
    testWidgets('renders list states and wires user actions to the cubit', (
      tester,
    ) async {
      final repository = _RecordingProvidersRepository(
        firstPage: _page(items: [_doctor()]),
        pageByNumber: {
          2: _page(
            page: 2,
            items: [_doctor(id: 'd02', name: 'Dr. Next')],
          ),
        },
      );
      final cubit = await _pumpList(tester, repository: repository);

      expect(find.text(_Text.title), findsOneWidget);
      expect(find.byType(ProviderCardSkeleton), findsAtLeastNWidgets(1));

      cubit.debugEmit(
        ProvidersListSuccess(
          filter: const ProviderFilter.empty(),
          items: [_doctor(), _organization()],
          pagination: _pagination(hasMore: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2 providers'), findsOneWidget);
      expect(find.text('Dr. Ada Yilmaz'), findsOneWidget);
      expect(find.text('Istanbul Health Institute'), findsOneWidget);

      cubit.debugEmit(
        ProvidersListSuccess(
          filter: const ProviderFilter(query: 'zzz'),
          items: const [],
          pagination: _pagination(hasMore: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      repository.requests.clear();
      expect(find.text(_Text.emptyNoResultsTitle), findsOneWidget);
      expect(find.text(_Text.clear), findsOneWidget);
      await tester.tap(find.text(_Text.clear));
      await _pumpUntilFound(tester, find.text('Dr. Ada Yilmaz'));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.filter, const ProviderFilter.empty());
      expect(cubit.state.filter, const ProviderFilter.empty());

      cubit.debugEmit(
        ProvidersListSuccess(
          filter: const ProviderFilter.empty(),
          items: const [],
          pagination: _pagination(hasMore: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      repository.requests.clear();
      expect(find.text(_Text.emptyNoDataTitle), findsOneWidget);
      await tester.tap(find.text(_Text.refresh));
      await _pumpUntilFound(tester, find.text('Dr. Ada Yilmaz'));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.filter, const ProviderFilter.empty());

      cubit.debugEmit(
        const ProvidersListFailure(
          filter: ProviderFilter(query: 'ada'),
          failure: NetworkFailure(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      repository.requests.clear();
      expect(find.text(_Text.networkTitle), findsOneWidget);
      await tester.tap(find.text(_Text.retry));
      await _pumpUntilFound(tester, find.text('Dr. Ada Yilmaz'));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.filter.query, 'ada');

      cubit.debugEmit(
        ProvidersListSuccess(
          filter: const ProviderFilter.empty(),
          items: [_doctor()],
          pagination: _pagination(hasMore: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      repository.requests.clear();
      await tester.enterText(find.byType(TextField), 'ada');
      await tester.pump(const Duration(milliseconds: 399));
      expect(repository.requests, isEmpty);

      await tester.pump(const Duration(milliseconds: 1));
      await _pumpUntilFound(tester, find.text('Dr. Ada Yilmaz'));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.filter.query, 'ada');

      cubit.debugEmit(
        ProvidersListSuccess(
          filter: const ProviderFilter.empty(),
          items: [_doctor(), _organization()],
          pagination: _pagination(hasMore: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      repository.requests.clear();
      await tester.tap(find.text(_Text.doctors));
      await _pumpUntilFound(tester, find.text('Dr. Ada Yilmaz'));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.filter.kind, ProviderKind.person);

      await tester.tap(find.text(_Text.doctors).first);
      await tester.pump(const Duration(milliseconds: 100));
      expect(repository.requests, hasLength(1));

      cubit.debugEmit(
        ProvidersListSuccess(
          filter: const ProviderFilter.empty(),
          items: [_doctor()],
          pagination: _pagination(hasMore: true),
          loadMoreFailed: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      repository.requests.clear();
      await _scrollUntilText(tester, _Text.loadMoreError);
      await tester.tap(find.text(_Text.loadMoreError));
      await _pumpUntilFound(tester, find.text('Dr. Next'));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.page, 2);
      expect(find.text('Dr. Next'), findsOneWidget);
    });
  });
}

Future<ProvidersListCubit> _pumpList(
  WidgetTester tester, {
  ProvidersListState? initialState,
  _RecordingProvidersRepository? repository,
}) async {
  final resolvedRepository =
      repository ??
      _RecordingProvidersRepository(firstPage: _page(items: [_doctor()]));
  final cubit = ProvidersListCubit(GetProviders(resolvedRepository));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });
  if (initialState != null) cubit.debugEmit(initialState);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.translationsPath,
      fallbackLocale: AppLocales.fallback,
      startLocale: AppLocales.english,
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      child: BlocProvider.value(
        value: cubit,
        child: const _ProvidersListTestApp(),
      ),
    ),
  );
  await _pumpUntilFound(tester, find.text(_Text.title));
  return cubit;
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
}

Future<void> _scrollUntilText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isNotEmpty) return;
  for (var i = 0; i < 8; i++) {
    await tester.drag(
      find.byType(ListView).last,
      const Offset(0, -260),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
}

class _ProvidersListTestApp extends StatelessWidget {
  const _ProvidersListTestApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      home: const ProvidersListPage(),
    );
  }
}

ProviderPage _page({
  int page = 1,
  required List<HealthcareProvider> items,
  bool hasMore = false,
}) {
  return ProviderPage(
    items: items,
    pagination: _pagination(page: page, hasMore: hasMore),
  );
}

PaginationInfo _pagination({int page = 1, bool hasMore = false}) {
  return PaginationInfo(
    page: page,
    limit: 20,
    total: hasMore ? 40 : null,
    hasMore: hasMore,
  );
}

Doctor _doctor({String id = 'd01', String name = 'Dr. Ada Yilmaz'}) {
  return Doctor(
    id: id,
    name: name,
    country: 'Türkiye',
    city: 'Istanbul',
    category: ProviderCategory.dermatology,
    rating: 4.8,
  );
}

Organization _organization() {
  return const Organization(
    id: 'o01',
    name: 'Istanbul Health Institute',
    country: 'Türkiye',
    city: 'Istanbul',
    type: OrganizationType.hospital,
    departments: [ProviderCategory.cardiology],
    doctorIds: ['d01'],
    rating: 4.6,
  );
}

class _RecordingProvidersRepository implements ProvidersRepository {
  _RecordingProvidersRepository({
    ProviderPage? firstPage,
    this.pageByNumber = const {},
  }) : firstPage = firstPage ?? _page(items: const []);

  final ProviderPage firstPage;
  final Map<int, ProviderPage> pageByNumber;
  final List<_Request> requests = [];

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) async {
    requests.add(_Request(filter: filter, page: page, limit: limit));
    return pageByNumber[page] ?? firstPage;
  }

  @override
  Future<HealthcareProvider> getProviderById(String id) {
    throw UnimplementedError();
  }
}

class _Request {
  const _Request({
    required this.filter,
    required this.page,
    required this.limit,
  });

  final ProviderFilter filter;
  final int page;
  final int limit;
}

abstract final class _Text {
  const _Text._();

  static const title = 'Providers';
  static const clear = 'Clear';
  static const refresh = 'Refresh';
  static const retry = 'Try again';
  static const doctors = 'Doctors';
  static const emptyNoResultsTitle = 'No providers found';
  static const emptyNoDataTitle = 'Nothing here yet';
  static const networkTitle = "You're offline";
  static const loadMoreError = "Couldn't load more";
}
