import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';
import 'package:medifinder/features/providers/presentation/widgets/debug_state_fab.dart';

/// Debug-only FAB to preview list UI states without touching data/network.
class ProvidersListDebugFab extends StatelessWidget {
  const ProvidersListDebugFab({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProvidersListCubit>();
    final filter = cubit.state.filter;

    void emitFailure(Failure failure) =>
        cubit.debugEmit(ProvidersListFailure(filter: filter, failure: failure));

    return DebugStateFab(
      options: [
        DebugStateOption(
          label: 'Loading',
          onSelected: () =>
              cubit.debugEmit(ProvidersListLoading(filter: filter)),
        ),
        DebugStateOption(
          label: 'Empty',
          onSelected: () => cubit.debugEmit(
            ProvidersListSuccess(
              filter: filter,
              items: const [],
              pagination: const PaginationInfo(
                page: 1,
                limit: 20,
                hasMore: false,
              ),
            ),
          ),
        ),
        DebugStateOption(
          label: 'Error · network',
          onSelected: () => emitFailure(const NetworkFailure()),
        ),
        DebugStateOption(
          label: 'Error · server',
          onSelected: () => emitFailure(const ServerFailure()),
        ),
        DebugStateOption(
          label: 'Error · timeout',
          onSelected: () => emitFailure(const TimeoutFailure()),
        ),
        DebugStateOption(label: 'Reload (real data)', onSelected: cubit.retry),
      ],
    );
  }
}
