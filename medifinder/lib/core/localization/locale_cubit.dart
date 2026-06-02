import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/localization/locale_mode.dart';
import 'package:medifinder/core/localization/locale_state.dart';

/// Thin bridge over easy_localization's locale handling.
///
/// easy_localization already holds and *persists* the active locale
/// (`saveLocale: true`), so this Cubit does not re-implement storage. It only
/// tracks intent (system vs manual) and forwards actions to the
/// easy_localization controller, keeping the rest of the app decoupled from
/// its BuildContext API.
///
/// The constructor takes no BuildContext on purpose: reading `context.locale`
/// during `BlocProvider.create` would register a `listen: true` dependency at
/// a point where the element can't handle updates. The active locale is read
/// from `context.locale` directly in the UI where needed; this Cubit only
/// owns the system/manual flag.
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit()
    : super(
        const LocaleState(mode: LocaleMode.system, locale: AppLocales.fallback),
      );

  /// Syncs the initial state from easy_localization. Call once after the first
  /// frame (e.g. from the root widget) with a context that is safe to read.
  void syncFrom(BuildContext context) {
    final easyLocalization = EasyLocalization.of(context)!;
    final current = easyLocalization.locale;
    final device = easyLocalization.deviceLocale;
    final mode = current.languageCode == device.languageCode
        ? LocaleMode.system
        : LocaleMode.manual;
    emit(LocaleState(mode: mode, locale: current));
  }

  /// Follow the device locale and forget any pinned choice.
  Future<void> useSystem(BuildContext context) async {
    final easyLocalization = EasyLocalization.of(context)!;
    final deviceLocale = easyLocalization.deviceLocale;
    await easyLocalization.resetLocale();
    await easyLocalization.deleteSaveLocale();
    emit(LocaleState(mode: LocaleMode.system, locale: deviceLocale));
  }

  /// Pin a specific [locale]; easy_localization persists it.
  Future<void> setLocale(BuildContext context, Locale locale) async {
    final easyLocalization = EasyLocalization.of(context)!;
    await easyLocalization.setLocale(locale);
    emit(LocaleState(mode: LocaleMode.manual, locale: locale));
  }
}
