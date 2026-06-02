import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// A small, tinted label used for categories and tags.
///
/// Not a control — for tappable filter chips use Material's [FilterChip]
/// directly. [color] tints the chip, defaulting to the theme primary. When
/// [selected] is true the chip becomes solid (filled) for stronger emphasis,
/// otherwise it uses a faded tint.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.color,
    this.selected = false,
  });

  final String label;
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.primary;
    final background = selected ? tint : tint.withValues(alpha: 0.12);
    final foreground = selected ? _onColor(tint) : tint;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.sm,
        vertical: context.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(context.spacing.radiusSm),
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Readable text color on top of [background] (selected chips are solid).
  Color _onColor(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : Colors.black;
  }
}
