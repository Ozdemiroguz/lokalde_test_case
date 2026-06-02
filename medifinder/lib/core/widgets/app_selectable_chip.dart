import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// Tappable pill with selected/unselected affordance.
class AppSelectableChip extends StatelessWidget {
  const AppSelectableChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final radius = BorderRadius.circular(s.radiusMd);
    return Material(
      color: selected
          ? context.colors.primary
          : context.colors.surfaceContainerLowest,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: s.md, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected
                  ? context.colors.primary
                  : context.colors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
