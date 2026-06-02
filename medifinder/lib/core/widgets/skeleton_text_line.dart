import 'package:flutter/material.dart';
import 'package:medifinder/core/widgets/skeleton.dart';

/// A shimmer bar centered inside the exact line box of a text style.
///
/// Use this when loading UI needs to reserve the same vertical space as the
/// final text, preventing layout jumps between skeleton and loaded states.
class SkeletonTextLine extends StatelessWidget {
  const SkeletonTextLine({
    super.key,
    required this.style,
    required this.width,
    this.barHeight,
    this.alignment = Alignment.centerLeft,
  });

  final TextStyle? style;
  final double width;
  final double? barHeight;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final fontSize = style?.fontSize ?? 14;
    final lineHeight = (style?.height ?? 1.35) * fontSize;
    return SizedBox(
      height: lineHeight,
      child: Align(
        alignment: alignment,
        child: Skeleton(width: width, height: barHeight ?? fontSize * 0.85),
      ),
    );
  }
}
