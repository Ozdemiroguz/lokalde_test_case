import 'package:flutter/material.dart';

/// Wraps a list item so it fades and slides up once on mount, staggered by
/// [index] for a cascading entrance. Pure Flutter (a single
/// [TweenAnimationBuilder]).
///
/// IMPORTANT: this should only animate the first screenful of items on the
/// initial load. In a lazily-built [ListView], every item that scrolls into
/// view mounts a fresh widget — if it animated, fast scrolling would leave
/// rows blank while they fade in. So pass [enabled] `false` for rows that
/// appear due to scrolling/pagination; they then render instantly.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 360),
    this.perItemDelay = const Duration(milliseconds: 45),
  });

  final int index;
  final Widget child;

  /// When false the child is returned as-is (no animation). Use for rows that
  /// enter via scrolling so they never appear blank.
  final bool enabled;

  final Duration duration;
  final Duration perItemDelay;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    final delay = perItemDelay * index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration + delay,
      curve: Interval(
        (delay.inMilliseconds / (duration + delay).inMilliseconds).clamp(
          0.0,
          0.9,
        ),
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 16),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
