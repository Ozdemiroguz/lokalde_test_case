import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// Compact rating indicator: a star icon plus the numeric value.
///
/// Null-safe by design — if [rating] is null the widget renders nothing
/// (`SizedBox.shrink`), so callers can pass an optional rating straight from
/// the model without guarding. Uses the `rating` color token.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.showValue = true});

  final double? rating;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    final value = rating;
    if (value == null) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 18, color: context.appColors.rating),
        if (showValue) ...[
          SizedBox(width: context.spacing.xs),
          Text(
            value.toStringAsFixed(1),
            style: context.text.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
