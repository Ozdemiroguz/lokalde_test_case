import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// Interactive 1–5 star rating input with a little pop animation as stars fill.
///
/// Pure Flutter: each star scales up briefly when it becomes selected
/// ([AnimatedScale]) and crossfades between outline/filled ([AnimatedSwitcher]).
/// Stateless — the parent owns [value] and updates it via [onChanged].
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var star = 1; star <= 5; star++)
          _Star(
            filled: star <= value,
            size: size,
            color: context.appColors.rating,
            onTap: () => onChanged(star),
          ),
      ],
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({
    required this.filled,
    required this.size,
    required this.color,
    required this.onTap,
  });

  final bool filled;
  final double size;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AnimatedScale(
          scale: filled ? 1.0 : 0.85,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_outline_rounded,
              key: ValueKey(filled),
              size: size,
              color: filled ? color : context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
