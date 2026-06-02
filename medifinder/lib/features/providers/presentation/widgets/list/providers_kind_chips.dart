import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/theme/theme_x.dart';
import 'package:medifinder/core/widgets/app_selectable_chip.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';

/// Quick type filter under the search bar: All / Doctors / Organizations.
class ProvidersKindChips extends StatelessWidget {
  const ProvidersKindChips({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final kind = context.select<ProvidersListCubit, ProviderKind?>(
      (cubit) => cubit.state.filter.kind,
    );

    void select(ProviderKind? next) {
      final filter = context.read<ProvidersListCubit>().state.filter;
      if (filter.kind == next) return;
      context.read<ProvidersListCubit>().applyFilter(filter.withKind(next));
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(s.lg, 0, s.lg, s.md),
      child: Row(
        children: [
          AppSelectableChip(
            label: AppStrings.listKindAll,
            selected: kind == null,
            onTap: () => select(null),
          ),
          SizedBox(width: s.sm),
          AppSelectableChip(
            label: AppStrings.listKindDoctors,
            selected: kind == ProviderKind.person,
            onTap: () => select(ProviderKind.person),
          ),
          SizedBox(width: s.sm),
          AppSelectableChip(
            label: AppStrings.listKindOrganizations,
            selected: kind == ProviderKind.organization,
            onTap: () => select(ProviderKind.organization),
          ),
        ],
      ),
    );
  }
}
