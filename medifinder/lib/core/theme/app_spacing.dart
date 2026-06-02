import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Spacing & radius design tokens, exposed through [ThemeData.extensions].
///
/// All padding, gaps and corner radii in the app reference these named values
/// (e.g. `context.spacing.md`) instead of magic numbers, so the visual rhythm
/// stays consistent and is changeable in one place. Implemented as a pure-Dart
/// [ThemeExtension] (no codegen). The values are layout constants, so they are
/// the same in light and dark — `lerp` simply returns the target.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 16,
    this.lg = 24,
    this.xl = 32,
    this.xxl = 48,
    this.radiusSm = 10,
    this.radiusMd = 16,
    this.radiusLg = 24,
  });

  /// Extra-small gap (4).
  final double xs;

  /// Small gap (8).
  final double sm;

  /// Medium / default gap (16).
  final double md;

  /// Large gap (24).
  final double lg;

  /// Extra-large gap (32).
  final double xl;

  /// Section-level gap (48).
  final double xxl;

  /// Small corner radius (10) — chips, small controls.
  final double radiusSm;

  /// Medium corner radius (16) — cards, buttons.
  final double radiusMd;

  /// Large corner radius (24) — sheets, hero surfaces.
  final double radiusLg;

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      xxl: lerpDouble(xxl, other.xxl, t)!,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t)!,
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t)!,
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t)!,
    );
  }
}
