import 'package:flutter/material.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_card.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';

/// Horizontal summary stats below the detail header.
///
/// Doctor and organization stats stay type-specific here instead of leaking
/// conditional UI into the page widget.
class ProviderStatStrip extends StatelessWidget {
  const ProviderStatStrip({super.key, required this.provider});

  final HealthcareProvider provider;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final tiles = _tilesFor(provider);
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) SizedBox(width: s.sm),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }

  List<_StatTile> _tilesFor(HealthcareProvider provider) {
    String? ratingText() => provider.rating?.toStringAsFixed(1);
    return switch (provider) {
      Doctor(:final experienceYears, :final category) => [
        if (experienceYears != null)
          _StatTile(
            icon: Icons.workspace_premium_rounded,
            value: AppStrings.statYears(experienceYears),
            label: AppStrings.statExperience,
          ),
        _StatTile(
          icon: Icons.medical_services_rounded,
          value: category.localizedLabel,
          label: AppStrings.statSpecialty,
        ),
        if (ratingText() case final r?)
          _StatTile(
            icon: Icons.star_rounded,
            value: r,
            label: AppStrings.statRating,
          ),
      ],
      Organization(:final doctorIds, :final departments) => [
        _StatTile(
          icon: Icons.groups_rounded,
          value: '${doctorIds.length}',
          label: AppStrings.statDoctors,
        ),
        _StatTile(
          icon: Icons.apartment_rounded,
          value: '${departments.length}',
          label: AppStrings.statDepartments,
        ),
        if (ratingText() case final r?)
          _StatTile(
            icon: Icons.star_rounded,
            value: r,
            label: AppStrings.statRating,
          ),
      ],
    };
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return AppCard.flat(
      padding: EdgeInsets.symmetric(horizontal: s.sm, vertical: s.md),
      child: Column(
        children: [
          Icon(icon, size: 20, color: context.colors.primary),
          SizedBox(height: s.xs),
          Text(
            value,
            style: context.text.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
