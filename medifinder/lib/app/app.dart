import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/app/app_dependencies.dart';
import 'package:medifinder/app/root_shell.dart';
import 'package:medifinder/app/router.dart';
import 'package:medifinder/core/localization/locale_cubit.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/core/theme/app_theme.dart';
import 'package:medifinder/core/theme/theme_cubit.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Root widget: exposes app-wide dependencies/cubits, theming and localization,
/// then renders the [RootShell].
class MediFinderApp extends StatelessWidget {
  const MediFinderApp({
    super.key,
    required this.prefs,
    required this.dependencies,
  });

  final SharedPreferences prefs;
  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MockConfig>.value(value: dependencies.mockConfig),
        RepositoryProvider<ProvidersRepository>.value(
          value: dependencies.providersRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(create: (_) => LocaleCubit()),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              onGenerateRoute: onGenerateRoute,
              navigatorObservers: [providerDetailRouteObserver],
              debugShowCheckedModeBanner: false,
              home: const RootShell(),
            );
          },
        ),
      ),
    );
  }
}
