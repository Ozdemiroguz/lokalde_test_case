import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/app/root_shell.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/localization/locale_cubit.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/core/theme/theme_cubit.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  testWidgets('RootShell boots and switches between Home and Settings tabs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final themeCubit = ThemeCubit(prefs);
    final localeCubit = LocaleCubit();
    addTearDown(themeCubit.close);
    addTearDown(localeCubit.close);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocales.supported,
        path: AppLocales.translationsPath,
        fallbackLocale: AppLocales.fallback,
        startLocale: AppLocales.english,
        useOnlyLangCode: true,
        useFallbackTranslations: true,
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<MockConfig>.value(value: MockConfig()),
            RepositoryProvider<ProvidersRepository>.value(
              value: const _FakeProvidersRepository(),
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeCubit>.value(value: themeCubit),
              BlocProvider<LocaleCubit>.value(value: localeCubit),
            ],
            child: const _RootShellTestApp(),
          ),
        ),
      ),
    );

    await _pumpUntilFound(tester, find.text('Providers'));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Search providers'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await _pumpUntilFound(tester, find.text('Guest User'));

    expect(find.text('Guest User'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await _pumpUntilFound(tester, find.text('Search providers'));

    expect(find.text('Providers'), findsOneWidget);
  });
}

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
}

class _RootShellTestApp extends StatelessWidget {
  const _RootShellTestApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeCubit>().state,
      home: const RootShell(),
    );
  }
}

class _FakeProvidersRepository implements ProvidersRepository {
  const _FakeProvidersRepository();

  @override
  Future<HealthcareProvider> getProviderById(String id) {
    throw UnimplementedError();
  }

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) async {
    return ProviderPage(
      items: const [
        Doctor(
          id: 'd01',
          name: 'Dr. Smoke',
          country: 'Türkiye',
          city: 'Istanbul',
          category: ProviderCategory.dermatology,
        ),
      ],
      pagination: PaginationInfo(page: page, limit: limit, hasMore: false),
    );
  }
}
