import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/localization/locale_cubit.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/core/network/mock_scenario.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/core/theme/theme_cubit.dart';
import 'package:medifinder/features/settings/presentation/pages/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  testWidgets('SettingsPage updates theme, locale and mock scenario', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

    final prefs = await SharedPreferences.getInstance();
    final themeCubit = ThemeCubit(prefs);
    final localeCubit = LocaleCubit();
    final mockConfig = MockConfig();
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
          providers: [RepositoryProvider<MockConfig>.value(value: mockConfig)],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeCubit>.value(value: themeCubit),
              BlocProvider<LocaleCubit>.value(value: localeCubit),
            ],
            child: const _SettingsTestApp(),
          ),
        ),
      ),
    );
    await _pumpUntilText(tester, 'Settings');

    expect(find.text('Guest User'), findsOneWidget);
    expect(find.text('guest@medifinder.example'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(themeCubit.state, ThemeMode.dark);
    expect(prefs.getString('theme_mode'), 'dark');

    await tester.tap(find.text('Türkçe'));
    await _pumpUntilText(tester, 'Ayarlar');
    expect(localeCubit.state.locale, AppLocales.turkish);
    expect(find.text('Misafir Kullanıcı'), findsOneWidget);

    await _scrollUntilText(tester, 'Mock senaryosu');
    await tester.tap(find.byType(DropdownMenu<MockScenario>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zaman aşımı').last);
    await tester.pumpAndSettle();

    expect(mockConfig.scenario, MockScenario.timeout);
  });
}

Future<void> _pumpUntilText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _scrollUntilText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isNotEmpty) return;
  for (var i = 0; i < 10; i++) {
    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
}

class _SettingsTestApp extends StatelessWidget {
  const _SettingsTestApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeCubit>().state,
      home: const SettingsPage(),
    );
  }
}
