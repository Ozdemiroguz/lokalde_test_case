import 'package:flutter/widgets.dart';

/// Supported locales and the translations asset path, in one place.
///
/// Referenced by both `main.dart` (EasyLocalization config) and the
/// settings UI (language toggle), so the list never drifts apart.
abstract final class AppLocales {
  const AppLocales._();

  static const turkish = Locale('tr');
  static const english = Locale('en');

  static const supported = <Locale>[turkish, english];

  /// Used as `fallbackLocale` and when no device match is found.
  static const fallback = english;

  static const translationsPath = 'assets/translations';
}
