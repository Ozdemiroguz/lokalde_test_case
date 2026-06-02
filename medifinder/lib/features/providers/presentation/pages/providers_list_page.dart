import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/app/routes.dart';
import 'package:medifinder/core/error/failure_x.dart';
import 'package:medifinder/core/localization/app_strings.dart';
import 'package:medifinder/core/ui_state/empty_type.dart';
import 'package:medifinder/core/widgets/empty_view.dart';
import 'package:medifinder/core/widgets/error_view.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_args.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_navigation.dart';
import 'package:medifinder/features/providers/presentation/widgets/list/providers_active_filters.dart';
import 'package:medifinder/features/providers/presentation/widgets/list/providers_kind_chips.dart';
import 'package:medifinder/features/providers/presentation/widgets/list/providers_list_debug_fab.dart';
import 'package:medifinder/features/providers/presentation/widgets/list/providers_list_header.dart';
import 'package:medifinder/features/providers/presentation/widgets/list/providers_result_list.dart';
import 'package:medifinder/features/providers/presentation/widgets/list/providers_search_bar.dart';
import 'package:medifinder/features/providers/presentation/widgets/provider_list_skeleton.dart';

/// Screen 1 — provider list with a search field and a filter entry point.
/// Renders the four UI states (loading / empty / error / data) and drives
/// infinite scroll.
class ProvidersListPage extends StatefulWidget {
  const ProvidersListPage({super.key});

  @override
  State<ProvidersListPage> createState() => _ProvidersListPageState();
}

class _ProvidersListPageState extends State<ProvidersListPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    // Trigger load-more a little before the very bottom.
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<ProvidersListCubit>().loadMore();
    }
  }

  Future<void> _openFilter(ProviderFilter current) async {
    final result = await Navigator.of(
      context,
    ).pushNamed(Routes.filter, arguments: current);
    if (result is ProviderFilter && result != current && mounted) {
      await context.read<ProvidersListCubit>().applyFilter(result);
    }
  }

  void _openDetail(HealthcareProvider provider) {
    ProviderDetailNavigation.open(
      context,
      ProviderDetailArgs(id: provider.id, kind: provider.kind),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: kDebugMode ? const ProvidersListDebugFab() : null,
      body: SafeArea(
        child: Column(
          children: [
            const ProvidersListHeader(),
            ProvidersSearchBar(onOpenFilter: _openFilter),
            const ProvidersKindChips(),
            const ProvidersActiveFilters(),
            Expanded(
              child: BlocBuilder<ProvidersListCubit, ProvidersListState>(
                builder: (context, state) {
                  return switch (state) {
                    ProvidersListInitial() ||
                    ProvidersListLoading() => const ProviderListSkeleton(),
                    ProvidersListFailure(:final failure) => AppErrorView(
                      type: failure.toErrorType(),
                      onRetry: () => context.read<ProvidersListCubit>().retry(),
                    ),
                    ProvidersListSuccess() when state.isEmpty => _EmptyResults(
                      filter: state.filter,
                    ),
                    ProvidersListSuccess() => ProvidersResultList(
                      state: state,
                      controller: _scrollController,
                      onTapProvider: _openDetail,
                      onRetryMore: () =>
                          context.read<ProvidersListCubit>().loadMore(),
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state for the list. Distinguishes "no matches for your search/filter"
/// (offers a Clear action) from "there's no data at all" (just a message).
class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.filter});

  final ProviderFilter filter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProvidersListCubit>();
    if (filter.hasAnyCriteria) {
      // Narrowed search/filter returned nothing → offer to clear it.
      return AppEmptyView(
        type: EmptyType.noResults,
        actionLabel: AppStrings.clear,
        onAction: cubit.clearFilters,
      );
    }
    // No criteria and still empty → the data set itself is empty; a refresh
    // (re-fetch) is the only sensible action.
    return AppEmptyView(
      type: EmptyType.noData,
      actionLabel: AppStrings.refresh,
      onAction: cubit.retry,
    );
  }
}
