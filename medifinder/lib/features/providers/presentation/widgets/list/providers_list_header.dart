import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/skeleton.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';

/// Header for the providers list: title + live result count.
class ProvidersListHeader extends StatelessWidget {
  const ProvidersListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final state = context.watch<ProvidersListCubit>().state;

    // Show a "Clear" shortcut on the title row whenever any search/filter is
    // active — fills the otherwise-empty right side and saves a trip into the
    // filter sheet to reset.
    final hasCriteria = state.filter.hasAnyCriteria;

    return Padding(
      padding: EdgeInsets.fromLTRB(s.lg, s.lg, s.lg, s.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.listTitle,
                  style: context.text.headlineSmall,
                ),
              ),
              if (hasCriteria)
                TextButton.icon(
                  onPressed: () =>
                      context.read<ProvidersListCubit>().clearFilters(),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(AppStrings.listClearAll),
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.primary,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          SizedBox(height: s.sm),
          SizedBox(
            height: 22,
            child: Align(
              alignment: Alignment.centerLeft,
              child: switch (state) {
                ProvidersListSuccess() => Text(
                  AppStrings.listResultsCount(state.items.length),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1,
                  ),
                ),
                ProvidersListFailure() => const SizedBox.shrink(),
                _ => const Skeleton(width: 90, height: 12),
              },
            ),
          ),
        ],
      ),
    );
  }
}
