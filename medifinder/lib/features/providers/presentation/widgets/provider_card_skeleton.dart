import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/skeleton.dart';
import 'package:medifinder/core/widgets/skeleton_text_line.dart';

/// Loading placeholder that mirrors [ProviderCard] pixel-for-pixel: same card
/// padding, same 60px centered avatar, same vertical rhythm and a trailing
/// chevron gap. Each shimmer bar sits inside a box whose height matches the
/// real text style's line box (fontSize × height), so the total card height
/// equals the loaded card and there's no jump on transition.
class ProviderCardSkeleton extends StatelessWidget {
  const ProviderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return AppCard(
      padding: EdgeInsets.all(s.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Skeleton.circle(size: 60),
          SizedBox(width: s.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name — matches the titleMedium line box.
                SkeletonTextLine(
                  style: context.text.titleMedium,
                  width: 150,
                  barHeight: 14,
                ),
                SizedBox(height: s.xs),
                // Location — matches the bodySmall line box.
                SkeletonTextLine(
                  style: context.text.bodySmall,
                  width: 110,
                  barHeight: 11,
                ),
                SizedBox(height: s.sm),
                // Category chip — matches AppChip height (labelSmall + xs pad).
                const Skeleton(width: 84, height: 24, radius: 10),
              ],
            ),
          ),
          SizedBox(width: s.xs),
          // Chevron placeholder — same trailing footprint, invisible.
          const Icon(Icons.chevron_right_rounded, color: Colors.transparent),
        ],
      ),
    );
  }
}
