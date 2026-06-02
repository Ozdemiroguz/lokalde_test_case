import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_toggle_option.dart';

/// A modern pill-style segmented toggle matching the app's design language.
///
/// A rounded track holds the options; the selected one gets a solid white/dark
/// "thumb" with a soft shadow that slides via [AnimatedAlign]. Replaces
/// Material's [SegmentedButton] for a softer, more premium look. Generic over
/// the value type so it works for theme mode, language, etc.
class AppSegmentedToggle<T> extends StatelessWidget {
  const AppSegmentedToggle({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<AppToggleOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final radius = BorderRadius.circular(s.radiusMd);
    final selectedIndex = options
        .indexWhere((o) => o.value == value)
        .clamp(0, options.length - 1);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: radius,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumbWidth = constraints.maxWidth / options.length;
          return Stack(
            children: [
              // Sliding selected "thumb".
              AnimatedAlign(
                alignment: Alignment(
                  options.length == 1
                      ? 0
                      : -1 + (selectedIndex * 2 / (options.length - 1)),
                  0,
                ),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Container(
                  width: thumbWidth,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: BorderRadius.circular(s.radiusSm),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final option in options)
                    Expanded(
                      child: _Segment(
                        label: option.label,
                        selected: option.value == value,
                        onTap: () => onChanged(option.value),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.spacing.radiusSm),
      child: SizedBox(
        height: 36,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: context.text.labelLarge!.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? context.colors.onPrimary
                  : context.colors.onSurfaceVariant,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
