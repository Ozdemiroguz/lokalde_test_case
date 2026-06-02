import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/skeleton.dart';

/// Circular provider avatar backed by a disk-cached network image — the single
/// avatar widget used everywhere (list cards and the detail cover).
///
/// Handles all states gracefully:
/// - while loading → a circular [Skeleton] shimmer,
/// - on error / null url → a neutral person-icon placeholder,
///
/// [onCover] switches to a light style (white ring + translucent fallback)
/// for use on top of the colored detail cover; otherwise it uses theme colors.
/// `ClipOval` guarantees a clean circle with no square corners leaking.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.size = 48,
    this.onCover = false,
    this.heroTag,
  });

  final String? imageUrl;
  final double size;
  final bool onCover;

  /// When set, the avatar is wrapped in a [Hero] so it animates smoothly
  /// between screens (e.g. list card → detail cover). Use the provider id.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final hasUrl = url != null && url.trim().isNotEmpty;

    final avatar = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, _) => Skeleton.circle(size: size),
                errorWidget: (_, _, _) =>
                    _Placeholder(size: size, onCover: onCover),
              )
            : _Placeholder(size: size, onCover: onCover),
      ),
    );

    final framed = onCover
        // White translucent ring for legibility on the colored cover.
        ? Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 3,
              ),
            ),
            child: avatar,
          )
        : avatar;

    if (heroTag == null) return framed;
    return Hero(
      tag: heroTag!,
      // Keep it circular while flying between screens.
      createRectTween: (begin, end) =>
          MaterialRectArcTween(begin: begin, end: end),
      child: framed,
    );
  }
}

/// Neutral fallback shown when there is no image or it failed to load.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size, required this.onCover});

  final double size;
  final bool onCover;

  @override
  Widget build(BuildContext context) {
    if (onCover) {
      return ColoredBox(
        color: Colors.white.withValues(alpha: 0.18),
        child: Icon(
          Icons.person_rounded,
          size: size * 0.5,
          color: Colors.white,
        ),
      );
    }
    return ColoredBox(
      color: context.colors.primaryContainer,
      child: Icon(
        Icons.person_outline_rounded,
        size: size * 0.55,
        color: context.colors.onPrimaryContainer,
      ),
    );
  }
}
