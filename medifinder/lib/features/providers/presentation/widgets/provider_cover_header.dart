import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';

/// The shared cover shell used by both the real detail header and its skeleton,
/// so their heights are guaranteed identical.
///
/// It owns the gradient/neutral background, rounded bottom, decorative blobs,
/// top inset and the column layout (avatar → name → meta → location). Callers
/// supply the inner pieces ([avatar], [name], [meta], [location]); the spacing
/// between them lives here, in one place.
class ProviderCoverHeader extends StatelessWidget {
  const ProviderCoverHeader({
    super.key,
    required this.avatar,
    required this.name,
    required this.meta,
    required this.location,
    this.coverColor,
    this.rectangularBlobs = false,
  });

  /// Avatar widget (sized by the caller).
  final Widget avatar;

  /// Name line (real Text or a shimmer bar).
  final Widget name;

  /// Category chip + rating row (or shimmer).
  final Widget meta;

  /// Location line (or shimmer).
  final Widget location;

  /// When null, a flat neutral cover is used (skeleton). When provided, a
  /// category-tinted gradient + decorative blobs are drawn (real header).
  final Color? coverColor;

  /// Use angular (rounded-rectangle) decorative shapes instead of circular
  /// blobs — for organizations, evoking a built/structured "place".
  final bool rectangularBlobs;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final topInset = MediaQuery.paddingOf(context).top + s.md;
    // Loading uses the SAME gradient + blobs, just in a grey tone instead of
    // the category color. The structure is identical to the loaded header.
    final base = coverColor ?? context.colors.surfaceContainerHighest;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              base.withValues(alpha: 0.95),
              base.withValues(alpha: 0.55),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -30,
              child: _Blob(
                size: 160,
                color: Colors.white.withValues(alpha: 0.10),
                rectangular: rectangularBlobs,
              ),
            ),
            Positioned(
              bottom: -50,
              left: -40,
              child: _Blob(
                size: 180,
                color: Colors.white.withValues(alpha: 0.07),
                rectangular: rectangularBlobs,
              ),
            ),
            // Organizations get an extra angular block (a faux building face)
            // to reinforce the "place / structure" feel.
            if (rectangularBlobs)
              Positioned(
                top: -20,
                right: 40,
                child: _Blob(
                  size: 90,
                  color: Colors.white.withValues(alpha: 0.06),
                  rectangular: true,
                ),
              ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(s.lg, topInset, s.lg, s.md),
              child: Column(
                children: [
                  avatar,
                  SizedBox(height: s.md),
                  name,
                  SizedBox(height: s.sm),
                  meta,
                  SizedBox(height: s.sm),
                  location,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft decorative shape on the cover background — a circle by default, or a
/// rounded rectangle (angular) when [rectangular] is set, for organizations.
class _Blob extends StatelessWidget {
  const _Blob({
    required this.size,
    required this.color,
    this.rectangular = false,
  });

  final double size;
  final Color color;
  final bool rectangular;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: rectangular ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: rectangular ? BorderRadius.circular(28) : null,
      ),
    );
  }
}
