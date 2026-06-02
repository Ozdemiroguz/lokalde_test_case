import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/app_colors.dart';
import 'package:medifinder/core/theme/app_elevation.dart';
import 'package:medifinder/core/theme/app_spacing.dart';

/// Builds the app's light and dark [ThemeData].
///
/// Material 3 with a single seed (the MediFinder brand blue) refined toward a
/// minimal-premium look: a soft tinted background with white cards, generous
/// rounding, quiet borders and a clean type scale. The Inter font and the
/// design-token extensions ([AppSpacing], [AppColors], [AppElevation]) are
/// wired here. Pure Material + ThemeExtension — no theming packages.
abstract final class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF0F6FC4); // refined, slightly brighter blue
  static const _fontFamily = 'Inter';

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    var colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    // Custom surfaces for a calm, premium feel: a faintly tinted page
    // background and crisp white (or near-black) cards that read as elevated
    // by contrast + soft shadow rather than heavy Material tinting.
    colorScheme = isDark
        ? colorScheme.copyWith(
            surface: const Color(0xFF0F1115),
            surfaceContainerLowest: const Color(0xFF15181E),
            surfaceContainerLow: const Color(0xFF181C23),
            surfaceContainer: const Color(0xFF1C212A),
            outlineVariant: const Color(0xFF2A2F38),
          )
        : colorScheme.copyWith(
            surface: const Color(0xFFF6F8FB),
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: Colors.white,
            surfaceContainer: Colors.white,
            outlineVariant: const Color(0xFFE6EAF0),
          );

    final base = ThemeData(
      colorScheme: colorScheme,
      fontFamily: _fontFamily,
      useMaterial3: true,
    );

    final radiusMd = BorderRadius.circular(16);

    return base.copyWith(
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: _textTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: colorScheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.12),
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return base.textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[
        const AppSpacing(),
        isDark ? AppColors.dark : AppColors.light,
        isDark ? AppElevation.dark : AppElevation.light,
      ],
    );
  }

  /// Tightens headings (negative tracking, bold) and relaxes body line-height
  /// for an editorial, premium rhythm.
  static TextTheme _textTheme(TextTheme base) {
    return base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.25,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
      ),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.45),
      bodySmall: base.bodySmall?.copyWith(height: 1.4),
    );
  }
}
