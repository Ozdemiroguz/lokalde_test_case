import 'package:flutter/material.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_avatar.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/core/widgets/app_chip.dart';
import 'package:medifinder/features/providers/presentation/models/doctor_card_model.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';
import 'package:medifinder/features/providers/presentation/widgets/rating_stars.dart';

/// List row for a doctor: round avatar, name + rating, location, a specialty
/// chip, and — when present — the organization they work at.
///
/// Driven by a [DoctorCardModel]: optional fields are simply absent when null
/// (location / organization), so the card adapts to both the full list data and
/// a lightweight relation ref without flags.
class DoctorCard extends StatelessWidget {
  const DoctorCard({super.key, required this.model, this.onTap});

  final DoctorCardModel model;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final location = model.location;
    final organizationName = model.organizationName;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(s.md),
      child: Row(
        children: [
          AppAvatar(
            imageUrl: model.photoUrl,
            size: 60,
            heroTag: 'provider-avatar-${model.id}',
          ),
          SizedBox(width: s.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        model.name,
                        style: context.text.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (model.rating != null) ...[
                      SizedBox(width: s.sm),
                      RatingStars(rating: model.rating),
                    ],
                  ],
                ),
                if (location != null && location.isNotEmpty) ...[
                  SizedBox(height: s.xs),
                  Text(
                    location,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (organizationName != null) ...[
                  SizedBox(height: s.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.business_rounded,
                        size: 14,
                        color: context.colors.onSurfaceVariant,
                      ),
                      SizedBox(width: s.xs),
                      Expanded(
                        child: Text(
                          organizationName,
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
                SizedBox(height: s.sm),
                AppChip(
                  label: model.category.localizedLabel,
                  color: model.category.color(context.appColors),
                ),
              ],
            ),
          ),
          SizedBox(width: s.xs),
          Icon(
            Icons.chevron_right_rounded,
            color: context.colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
