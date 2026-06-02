import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:medifinder/app/app_dependencies.dart';
import 'package:medifinder/app/app.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final dependencies = AppDependencies.create();

  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.translationsPath,
      fallbackLocale: AppLocales.fallback,
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      child: MediFinderApp(prefs: prefs, dependencies: dependencies),
    ),
  );
}
