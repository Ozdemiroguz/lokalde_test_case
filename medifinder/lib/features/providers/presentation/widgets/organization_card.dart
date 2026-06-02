import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/app_chip.dart';
import 'package:medifinder/features/providers/presentation/models/organization_card_model.dart';
import 'package:medifinder/features/providers/presentation/organization_type_x.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';

/// List row for an organization (clinic / hospital). Deliberately a *banner*,
/// not a row — so it reads as a "place" at a glance, clearly distinct from the
/// compact, person-shaped [DoctorCard]:
///   - a tinted cover strip topped by the big type icon, a type badge and rating
///   - name + location
///   - department chips (first few + "+N")
///   - a footer strip with the doctor-count.
///
/// Driven by an [OrganizationCardModel]: a null `doctorCount` hides the footer,
/// empty `departments` hides the chips, null `location` hides that row — so it
/// adapts to both full list data and a lightweight relation ref.
class OrganizationCard extends StatelessWidget {
  const OrganizationCard({super.key, required this.model, this.onTap});

  final OrganizationCardModel model;
  final VoidCallback? onTap;

  /// How many department chips to show before collapsing the rest into "+N".
  static const _maxChips = 3;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final accent = context.colors.primary;
    final location = model.location;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Cover(
            type: model.type,
            photoUrl: model.photoUrl,
            rating: model.rating,
            accent: accent,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(s.md, s.md, s.md, s.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.name,
                  style: context.text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (location != null && location.isNotEmpty) ...[
                  SizedBox(height: s.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: context.colors.onSurfaceVariant,
                      ),
                      SizedBox(width: s.xs),
                      Expanded(
                        child: Text(
                          location,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (model.departments.isNotEmpty) ...[
                  SizedBox(height: s.sm),
                  _DepartmentChips(
                    departments: model.departments,
                    max: _maxChips,
                  ),
                ],
              ],
            ),
          ),
          if (model.doctorCount != null)
            _DoctorCountFooter(count: model.doctorCount!),
        ],
      ),
    );
  }
}

/// The tinted top strip: a big type icon watermark, a type badge and rating.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.type,
    required this.photoUrl,
    required this.rating,
    required this.accent,
  });

  final OrganizationType type;
  final String? photoUrl;
  final double? rating;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;
    // On a photo, the badge/rating sit over a dark scrim and use light colors.
    final onPhoto = hasPhoto;
    return SizedBox(
      height: 88,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasPhoto) ...[
            // Building/facility photo as the banner background.
            CachedNetworkImage(
              imageUrl: photoUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) =>
                  ColoredBox(color: accent.withValues(alpha: 0.10)),
              errorWidget: (_, _, _) => _IconBand(type: type, accent: accent),
            ),
            // Dark scrim so the badge/rating stay legible over any image.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black54, Colors.black26],
                ),
              ),
            ),
          ] else
            _IconBand(type: type, accent: accent),
          // Type badge (top-left) + rating (top-right).
          Padding(
            padding: EdgeInsets.all(s.md),
            child: Row(
              children: [
                _TypeBadge(
                  icon: type.icon,
                  label: type.localizedLabel,
                  accent: accent,
                ),
                const Spacer(),
                if (rating != null)
                  _CoverRating(rating: rating!, onPhoto: onPhoto),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The no-photo fallback band: a faint tint with a large type-icon watermark.
class _IconBand extends StatelessWidget {
  const _IconBand({required this.type, required this.accent});

  final OrganizationType type;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: accent.withValues(alpha: 0.10)),
        ),
        Positioned(
          right: -8,
          bottom: -12,
          child: Icon(
            type.icon,
            size: 80,
            color: accent.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}

/// Solid type pill (icon + label) shown on the cover.
class _TypeBadge extends StatelessWidget {
  const _TypeBadge({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s.sm, vertical: s.xs),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(s.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.colors.onPrimary),
          SizedBox(width: s.xs),
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverRating extends StatelessWidget {
  const _CoverRating({required this.rating, this.onPhoto = false});

  final double rating;

  /// When the rating sits over a photo scrim, render it in white for contrast.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final textColor = onPhoto ? Colors.white : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: 16,
          color: onPhoto ? Colors.white : context.appColors.rating,
        ),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: context.text.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

/// Up to [max] department chips, with a trailing "+N" when there are more.
class _DepartmentChips extends StatelessWidget {
  const _DepartmentChips({required this.departments, required this.max});

  final List<ProviderCategory> departments;
  final int max;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final shown = departments.take(max).toList();
    final extra = departments.length - shown.length;
    return Wrap(
      spacing: s.xs,
      runSpacing: s.xs,
      children: [
        for (final d in shown) AppChip(label: d.localizedLabel),
        if (extra > 0) AppChip(label: '+$extra'),
      ],
    );
  }
}

/// Footer strip with the staff count and a chevron — the "place" affordance.
class _DoctorCountFooter extends StatelessWidget {
  const _DoctorCountFooter({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Container(
      padding: EdgeInsets.fromLTRB(s.md, s.sm, s.md, s.sm),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.groups_rounded,
            size: 18,
            color: context.colors.onSurfaceVariant,
          ),
          SizedBox(width: s.sm),
          Expanded(
            child: Text(
              AppStrings.cardDoctorCount(count),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
