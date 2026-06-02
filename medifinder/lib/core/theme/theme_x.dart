import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/app_colors.dart';
import 'package:medifinder/core/theme/app_elevation.dart';
import 'package:medifinder/core/theme/app_spacing.dart';

/// Ergonomic accessors for theme data and design tokens.
///
/// Collapses the verbose `Theme.of(context).extension<AppSpacing>()!` into
/// `context.spacing`, and exposes Material's `colorScheme` / `textTheme` as
/// `context.colors` / `context.text`. The `!` is safe because all extensions
/// are always registered in [ThemeData.extensions] (see `app_theme.dart`).
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get text => Theme.of(this).textTheme;

  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;

  AppColors get appColors => Theme.of(this).extension<AppColors>()!;

  AppElevation get appElevation => Theme.of(this).extension<AppElevation>()!;
}
