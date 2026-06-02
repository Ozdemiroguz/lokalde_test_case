import 'package:flutter/material.dart';

/// Shadow / elevation design tokens.
///
/// Cards and raised surfaces use these named [BoxShadow] sets instead of
/// ad-hoc shadows, keeping depth consistent. Shadows are softer/darker in
/// light mode and nearly flat in dark mode (dark surfaces convey elevation by
/// tone, not shadow). Pure-Dart [ThemeExtension], no codegen.
@immutable
class AppElevation extends ThemeExtension<AppElevation> {
  const AppElevation({required this.card});

  /// Shadow for resting cards (provider cards, list tiles).
  final List<BoxShadow> card;

  static final light = AppElevation(
    card: [
      // Very soft, wide, low-opacity shadow — premium/minimal depth that reads
      // as "lifted off the page" without a hard drop shadow.
      BoxShadow(
        color: const Color(0xFF0B1B3A).withValues(alpha: 0.04),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: const Color(0xFF0B1B3A).withValues(alpha: 0.03),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static const dark = AppElevation(card: <BoxShadow>[]);

  @override
  AppElevation copyWith({List<BoxShadow>? card}) {
    return AppElevation(card: card ?? this.card);
  }

  @override
  AppElevation lerp(ThemeExtension<AppElevation>? other, double t) {
    if (other is! AppElevation) return this;
    return AppElevation(card: BoxShadow.lerpList(card, other.card, t) ?? card);
  }
}
