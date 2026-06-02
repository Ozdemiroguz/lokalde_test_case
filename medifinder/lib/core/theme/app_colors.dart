import 'package:flutter/material.dart';

/// Semantic color tokens that Material's [ColorScheme] does NOT provide.
///
/// Roles that Material already covers (primary, surface, error, outline …) are
/// read from `Theme.of(context).colorScheme`. This extension only adds the
/// app-specific semantics on top: success / warning / info, a brand accent, a
/// rating (star) color, and a palette used to tint provider categories.
///
/// Pure-Dart [ThemeExtension] (no codegen). Separate light/dark instances are
/// provided so colors animate correctly across theme changes via [lerp].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.brand,
    required this.rating,
    required this.categoryPalette,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color brand;

  /// Star / rating accent.
  final Color rating;

  /// A fixed palette used to give each provider category a distinct tint.
  /// Indexed by `ProviderCategory.index` at the presentation layer (kept here
  /// as a plain list so this token stays domain-agnostic).
  final List<Color> categoryPalette;

  static const light = AppColors(
    success: Color(0xFF2E7D32),
    warning: Color(0xFFED6C02),
    info: Color(0xFF0288D1),
    brand: Color(0xFF0061A4),
    rating: Color(0xFFF5A623),
    categoryPalette: [
      Color(0xFFD32F2F), // cardiology
      Color(0xFF7B1FA2), // dermatology
      Color(0xFF00838F), // dentistry
      Color(0xFF512DA8), // neurology
      Color(0xFF1565C0), // orthopedics
      Color(0xFFEF6C00), // pediatrics
      Color(0xFF00695C), // ophthalmology
      Color(0xFF455A64), // generalPractice
    ],
  );

  static const dark = AppColors(
    success: Color(0xFF66BB6A),
    warning: Color(0xFFFFB74D),
    info: Color(0xFF4FC3F7),
    brand: Color(0xFF9ECAFF),
    rating: Color(0xFFFFC857),
    categoryPalette: [
      Color(0xFFEF9A9A), // cardiology
      Color(0xFFCE93D8), // dermatology
      Color(0xFF80DEEA), // dentistry
      Color(0xFFB39DDB), // neurology
      Color(0xFF90CAF9), // orthopedics
      Color(0xFFFFCC80), // pediatrics
      Color(0xFF80CBC4), // ophthalmology
      Color(0xFFB0BEC5), // generalPractice
    ],
  );

  /// Safe lookup into [categoryPalette] (wraps around if out of range).
  Color categoryColor(int index) =>
      categoryPalette[index % categoryPalette.length];

  @override
  AppColors copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? brand,
    Color? rating,
    List<Color>? categoryPalette,
  }) {
    return AppColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      brand: brand ?? this.brand,
      rating: rating ?? this.rating,
      categoryPalette: categoryPalette ?? this.categoryPalette,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      rating: Color.lerp(rating, other.rating, t)!,
      categoryPalette: _lerpPalette(categoryPalette, other.categoryPalette, t),
    );
  }

  static List<Color> _lerpPalette(List<Color> a, List<Color> b, double t) {
    final length = a.length < b.length ? a.length : b.length;
    return List<Color>.generate(length, (i) => Color.lerp(a[i], b[i], t)!);
  }
}
