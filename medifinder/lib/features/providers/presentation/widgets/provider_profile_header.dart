import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_avatar.dart';
import 'package:medifinder/core/widgets/skeleton.dart';
import 'package:medifinder/core/widgets/skeleton_text_line.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/presentation/organization_type_x.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';
import 'package:medifinder/features/providers/presentation/widgets/full_screen_image_page.dart';
import 'package:medifinder/features/providers/presentation/widgets/organization_cover_image.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_cover_header.dart';

/// The detail screen's profile header — one widget for both the real and the
/// loading states, so they are guaranteed identical in size and layout.
///
/// When [provider] is null it renders the loading variant: the exact same
/// structure with a neutral (grey) cover and shimmer placeholders in place of
/// the avatar, name, chip and location. When non-null it shows the real,
/// category-tinted header.
class ProviderProfileHeader extends StatelessWidget {
  const ProviderProfileHeader({super.key, this.provider, this.loadingKind});

  final HealthcareProvider? provider;

  /// In the loading variant ([provider] == null), shapes the placeholder to the
  /// known provider kind: a round avatar for a doctor, an angular block for an
  /// organization. Null → neutral (round) shape.
  final ProviderKind? loadingKind;

  static const _avatarSize = 108.0;

  @override
  Widget build(BuildContext context) {
    final p = provider;
    return p == null ? _buildLoading(context) : _buildLoaded(context, p);
  }

  Widget _buildLoaded(BuildContext context, HealthcareProvider p) {
    final s = context.spacing;
    final photoUrl = p.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.trim().isNotEmpty;
    final isOrg = p is Organization;
    // People get a round avatar; places (organizations) get an angular,
    // rounded-rectangle image — a building rather than a person.
    final Widget image = isOrg
        ? OrganizationCoverImage(
            type: p.type,
            size: _avatarSize,
            imageUrl: photoUrl,
            heroTag: 'provider-avatar-${p.id}',
          )
        : AppAvatar(
            imageUrl: photoUrl,
            size: _avatarSize,
            onCover: true,
            heroTag: 'provider-avatar-${p.id}',
          );
    return ProviderCoverHeader(
      coverColor: _coverColor(context, p),
      rectangularBlobs: isOrg,
      // Tap the photo to view it full screen (only when there's a real image).
      avatar: hasPhoto
          ? GestureDetector(
              onTap: () =>
                  FullScreenImagePage.open(context, imageUrl: photoUrl),
              child: image,
            )
          : image,
      name: Text(
        p.name,
        style: context.text.headlineSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        textAlign: TextAlign.center,
      ),
      meta: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: s.sm,
        children: [
          // Type-specific primary chip: a doctor's specialty, an org's type.
          _CoverChip(label: _primaryLabel(p)),
          if (p.rating != null) _CoverRating(rating: p.rating!),
        ],
      ),
      location: _Location(text: '${p.city}, ${p.country}'),
    );
  }

  Color _coverColor(BuildContext context, HealthcareProvider p) {
    return switch (p) {
      Doctor(:final category) => category.color(context.appColors),
      Organization() => context.colors.primary,
    };
  }

  String _primaryLabel(HealthcareProvider p) {
    return switch (p) {
      Doctor(:final category) => category.localizedLabel,
      Organization(:final type) => type.localizedLabel,
    };
  }

  Widget _buildLoading(BuildContext context) {
    final isOrg = loadingKind == ProviderKind.organization;
    return ProviderCoverHeader(
      // Neutral grey cover while loading; same shell → same height.
      coverColor: null,
      rectangularBlobs: isOrg,
      avatar: _AvatarSkeleton(size: _avatarSize, rectangular: isOrg),
      name: SkeletonTextLine(
        style: context.text.headlineSmall,
        width: 200,
        alignment: Alignment.center,
      ),
      // A chip-shaped placeholder, same build as _CoverChip but shimmering.
      meta: const _CoverChip.skeleton(),
      location: SkeletonTextLine(
        style: context.text.bodyMedium,
        width: 140,
        alignment: Alignment.center,
      ),
    );
  }
}

/// Header image placeholder matching AppAvatar / OrganizationCoverImage's white
/// ring. Round for a doctor, rounded-rectangle for an organization.
class _AvatarSkeleton extends StatelessWidget {
  const _AvatarSkeleton({required this.size, this.rectangular = false});

  final double size;
  final bool rectangular;

  @override
  Widget build(BuildContext context) {
    final ring = Colors.white.withValues(alpha: 0.6);
    if (rectangular) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: ring, width: 3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Skeleton(width: size, height: size),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 3),
      ),
      child: Skeleton.circle(size: size),
    );
  }
}

class _Location extends StatelessWidget {
  const _Location({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.location_on_outlined, size: 16, color: Colors.white70),
        const SizedBox(width: 4),
        Text(
          text,
          style: context.text.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}

/// Translucent white chip for the category. The [_CoverChip.skeleton]
/// constructor builds the same box with a shimmer bar inside, so the loading
/// and loaded chips have the same height.
class _CoverChip extends StatelessWidget {
  const _CoverChip({required this.label}) : _skeleton = false;
  const _CoverChip.skeleton() : label = '', _skeleton = true;

  final String label;
  final bool _skeleton;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.xs),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(s.radiusSm),
      ),
      child: _skeleton
          ? SizedBox(
              height: (context.text.labelLarge?.fontSize ?? 14) * 1.2,
              child: const Center(
                widthFactor: 1,
                child: Skeleton(width: 90, height: 11),
              ),
            )
          : Text(
              label,
              style: context.text.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}

/// Rating shown in white for the colored cover.
class _CoverRating extends StatelessWidget {
  const _CoverRating({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: Colors.white),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: context.text.labelLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
