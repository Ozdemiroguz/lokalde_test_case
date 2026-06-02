import 'package:flutter/widgets.dart';
import 'package:medifinder/core/localization/locale_mode.dart';

/// State for [LocaleCubit].
///
/// The source of truth for the *active* locale is easy_localization itself
/// (it persists the choice). This state only tracks the user's intent —
/// "follow the system" vs "I pinned a language" — plus the current locale
/// for convenience in the UI.
@immutable
class LocaleState {
  const LocaleState({required this.mode, required this.locale});

  final LocaleMode mode;
  final Locale locale;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocaleState && other.mode == mode && other.locale == locale;

  @override
  int get hashCode => Object.hash(mode, locale);
}
