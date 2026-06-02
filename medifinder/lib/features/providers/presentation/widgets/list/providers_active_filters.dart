import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/provider_category_x.dart';

/// A horizontally-scrolling strip of the currently active facet filters, each
/// removable on its own (✕). Hidden entirely when no facet is active, so it
/// takes no space. The free-text query is intentionally excluded — it lives in
/// (and is cleared from) the search field.
///
/// `kind` is shown here too even though the top chips also control it, so the
/// active-filter picture is complete and any facet can be removed in one place.
class ProvidersActiveFilters extends StatelessWidget {
  const ProvidersActiveFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final filter = context.select<ProvidersListCubit, ProviderFilter>(
      (cubit) => cubit.state.filter,
    );
    if (!filter.hasActiveFacets) return const SizedBox.shrink();

    final cubit = context.read<ProvidersListCubit>();
    final chips = <Widget>[
      if (filter.kind != null)
        _Chip(
          label: _kindLabel(filter.kind!),
          onRemoved: () => cubit.applyFilter(filter.withKind(null)),
        ),
      if (filter.country != null)
        _Chip(
          label: filter.country!,
          onRemoved: () => cubit.applyFilter(filter.copyWith(country: null)),
        ),
      if (filter.city != null)
        _Chip(
          label: filter.city!,
          onRemoved: () => cubit.applyFilter(filter.copyWith(city: null)),
        ),
      for (final category in filter.categories)
        _Chip(
          label: category.localizedLabel,
          onRemoved: () => cubit.applyFilter(filter.toggleCategory(category)),
        ),
      if (filter.minRating != null)
        _Chip(
          label: AppStrings.filterRatingPlus(
            filter.minRating!.toStringAsFixed(1),
          ),
          onRemoved: () => cubit.applyFilter(filter.copyWith(minRating: null)),
        ),
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(s.lg, 0, s.lg, s.sm),
        itemCount: chips.length,
        separatorBuilder: (_, _) => SizedBox(width: s.sm),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }

  String _kindLabel(ProviderKind kind) => switch (kind) {
    ProviderKind.person => AppStrings.listKindDoctors,
    ProviderKind.organization => AppStrings.listKindOrganizations,
  };
}

/// A single removable filter chip (label + ✕).
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onRemoved});

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return InputChip(
      label: Text(label),
      labelStyle: context.text.labelLarge?.copyWith(color: color),
      onDeleted: onRemoved,
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      deleteIconColor: color,
      backgroundColor: color.withValues(alpha: 0.10),
      side: BorderSide(color: color.withValues(alpha: 0.30)),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
