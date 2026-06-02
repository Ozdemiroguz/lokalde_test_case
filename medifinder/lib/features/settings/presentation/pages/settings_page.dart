import 'package:easy_localization/easy_localization.dart' show EasyLocalization;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_locales.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/localization/locale_cubit.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/core/network/mock_scenario.dart';
import 'package:medifinder/core/network/network_cache_options.dart';
import 'package:medifinder/core/theme/theme_cubit.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/app_dropdown_field.dart';
import 'package:medifinder/core/widgets/app_segmented_toggle.dart';
import 'package:medifinder/core/widgets/app_toggle_option.dart';
import 'package:medifinder/core/widgets/section_header.dart';
import 'package:medifinder/features/settings/presentation/mock_scenario_x.dart';

/// The Settings / Profile tab: a static profile header, theme & language
/// switches, and a developer-only mock-scenario selector to preview every
/// backend behavior (loading, empty, error, offline, retry…).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(s.lg, s.lg, s.lg, s.lg),
          children: [
            Text(AppStrings.settingsTitle, style: context.text.headlineSmall),
            SizedBox(height: s.lg),
            const _ProfileCard(),
            SizedBox(height: s.xl),
            SectionHeader(AppStrings.settingsAppearance),
            const _ThemeSelector(),
            SizedBox(height: s.md),
            const _LanguageSelector(),
            SizedBox(height: s.xl),
            SectionHeader(AppStrings.settingsDeveloper),
            const _TesterNote(),
            SizedBox(height: s.md),
            const _MockScenarioSelector(),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: context.colors.primaryContainer,
            child: Icon(
              Icons.person_rounded,
              size: 32,
              color: context.colors.onPrimaryContainer,
            ),
          ),
          SizedBox(width: s.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.settingsProfileName,
                  style: context.text.titleLarge,
                ),
                SizedBox(height: s.xs),
                Text(
                  AppStrings.settingsProfileEmail,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final mode = context.watch<ThemeCubit>().state;
    return AppCard.flat(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.settingsTheme, style: context.text.titleMedium),
          SizedBox(height: s.md),
          AppSegmentedToggle<ThemeMode>(
            value: mode,
            onChanged: (next) => context.read<ThemeCubit>().setMode(next),
            options: [
              AppToggleOption(
                value: ThemeMode.system,
                label: AppStrings.settingsThemeSystem,
              ),
              AppToggleOption(
                value: ThemeMode.light,
                label: AppStrings.settingsThemeLight,
              ),
              AppToggleOption(
                value: ThemeMode.dark,
                label: AppStrings.settingsThemeDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final current = EasyLocalization.of(context)!.locale;
    return AppCard.flat(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.settingsLanguage, style: context.text.titleMedium),
          SizedBox(height: s.md),
          AppSegmentedToggle<String>(
            value: current.languageCode,
            onChanged: (code) {
              final locale = code == AppLocales.turkish.languageCode
                  ? AppLocales.turkish
                  : AppLocales.english;
              context.read<LocaleCubit>().setLocale(context, locale);
            },
            options: [
              AppToggleOption(
                value: AppLocales.turkish.languageCode,
                label: AppStrings.settingsLanguageTurkish,
              ),
              AppToggleOption(
                value: AppLocales.english.languageCode,
                label: AppStrings.settingsLanguageEnglish,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A short, friendly note to whoever reviews/tests the app — explains there's
/// no real backend and the scenario switcher below is how to preview every
/// UI state.
class _TesterNote extends StatelessWidget {
  const _TesterNote();

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final accent = context.colors.primary;
    return Container(
      padding: EdgeInsets.all(s.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(s.radiusMd),
        border: Border.all(color: accent.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.waving_hand_rounded, size: 20, color: accent),
          SizedBox(width: s.sm),
          Expanded(
            child: Text(
              AppStrings.settingsNote,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurface,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MockScenarioSelector extends StatefulWidget {
  const _MockScenarioSelector();

  @override
  State<_MockScenarioSelector> createState() => _MockScenarioSelectorState();
}

class _MockScenarioSelectorState extends State<_MockScenarioSelector> {
  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final config = context.read<MockConfig>();
    return AppCard.flat(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.settingsMockScenarioHint,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: s.md),
          AppDropdownField<MockScenario>(
            value: config.scenario,
            label: AppStrings.settingsMockScenario,
            onSelected: (scenario) {
              if (scenario == null) return;
              setState(() {
                config
                  ..scenario = scenario
                  ..reset();
              });
              // Clear the HTTP cache so a previously cached success doesn't
              // mask the newly selected scenario (error / empty / slow).
              NetworkCacheOptions.store.clean();
            },
            entries: [
              for (final scenario in MockScenario.values)
                DropdownMenuEntry(
                  value: scenario,
                  label: scenario.localizedLabel,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
