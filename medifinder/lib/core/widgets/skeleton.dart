import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// A single shimmering placeholder block (gray rounded rectangle).
///
/// Compose several of these to mirror the real layout while loading. The
/// shimmer sweep is a pure-Flutter effect (animated [LinearGradient] +
/// [ShaderMask]) — no external `shimmer` package. Based on the official
/// Flutter cookbook "shimmer loading" technique.
class Skeleton extends StatefulWidget {
  const Skeleton({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.shape = BoxShape.rectangle,
    this.radius,
  });

  /// Convenience for a circular placeholder (e.g. an avatar) of [size].
  const Skeleton.circle({Key? key, required double size})
    : this(key: key, width: size, height: size, shape: BoxShape.circle);

  final double width;
  final double height;
  final BoxShape shape;
  final double? radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  )..repeat(min: -2, max: 2, period: const Duration(milliseconds: 1200));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final base = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final highlight = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.black.withValues(alpha: 0.02);

    final radius = widget.shape == BoxShape.circle
        ? null
        : BorderRadius.circular(widget.radius ?? context.spacing.radiusSm);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.1, 0.5, 0.9],
              begin: const Alignment(-1, -0.3),
              end: const Alignment(1, 0.3),
              transform: _SlidingGradientTransform(_controller.value),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: base,
          shape: widget.shape,
          borderRadius: radius,
        ),
      ),
    );
  }
}

/// Slides a gradient horizontally by [slidePercent] of the bounds width,
/// producing the shimmer sweep.
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
  }
}
