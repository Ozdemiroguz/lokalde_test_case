import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:medifinder/core/widgets/skeleton.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/features/providers/presentation/organization_type_x.dart';

/// The detail-cover image for an [Organization] — the angular counterpart to
/// the round [AppAvatar]. A rounded-rectangle framed by a white ring, evoking a
/// building/place rather than a person. Falls back to the org's type icon when
/// there's no photo.
class OrganizationCoverImage extends StatelessWidget {
  const OrganizationCoverImage({
    super.key,
    required this.type,
    required this.size,
    this.imageUrl,
    this.heroTag,
  });

  final OrganizationType type;
  final double size;
  final String? imageUrl;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final hasUrl = url != null && url.trim().isNotEmpty;
    final radius = BorderRadius.circular(24);

    final image = ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, _) => Skeleton(width: size, height: size),
                errorWidget: (_, _, _) => _IconFallback(size: size, type: type),
              )
            : _IconFallback(size: size, type: type),
      ),
    );

    // White translucent ring for legibility on the colored cover.
    final framed = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.6),
          width: 3,
        ),
      ),
      padding: const EdgeInsets.all(0),
      child: image,
    );

    if (heroTag == null) return framed;
    return Hero(tag: heroTag!, child: framed);
  }
}

class _IconFallback extends StatelessWidget {
  const _IconFallback({required this.size, required this.type});

  final double size;
  final OrganizationType type;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white.withValues(alpha: 0.18),
      child: Icon(type.icon, size: size * 0.5, color: Colors.white),
    );
  }
}
