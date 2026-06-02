import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/usecases/get_providers.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';

/// Drives the providers list: initial load, debounced search, filtering and
/// infinite-scroll pagination, all expressed as one active [ProviderFilter]
/// (query + facets combined with AND). Each query re-fetches from the
/// repository so loading/empty/error states surface naturally.
class ProvidersListCubit extends Cubit<ProvidersListState> {
  ProvidersListCubit(this._getProviders) : super(const ProvidersListInitial());

  final GetProviders _getProviders;

  static const _pageSize = 20;
  static const _searchDebounce = Duration(milliseconds: 400);

  Timer? _debounce;
  int _firstPageRequestId = 0;

  /// Initial load (page 1) with the current filter.
  Future<void> load() => _fetchFirstPage(state.filter);

  /// Debounced free-text search; resets to page 1.
  void search(String query) {
    _debounce?.cancel();
    if (query == state.filter.query) return;
    _debounce = Timer(_searchDebounce, () {
      _fetchFirstPage(state.filter.copyWith(query: query));
    });
  }

  /// Apply facet filter coming back from the filter page; resets to page 1.
  Future<void> applyFilter(ProviderFilter filter) {
    final current = state;
    if (filter == current.filter &&
        (current is ProvidersListSuccess || current is ProvidersListLoading)) {
      return Future.value();
    }
    return _fetchFirstPage(filter);
  }

  /// Clear all criteria and reload.
  Future<void> clearFilters() => _fetchFirstPage(const ProviderFilter.empty());

  /// Retry after a failed first load, keeping the current filter.
  Future<void> retry() => _fetchFirstPage(state.filter);

  /// Load the next page and append (infinite scroll). No-op unless we're in a
  /// success state with more pages and not already loading.
  Future<void> loadMore() async {
    final current = state;
    if (current is! ProvidersListSuccess) return;
    if (!current.hasMore || current.isLoadingMore) return;

    final requestId = _firstPageRequestId;
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));
    try {
      final next = await _getProviders(
        filter: current.filter,
        page: current.nextPage,
        limit: current.pagination.limit,
      );
      if (requestId != _firstPageRequestId || isClosed) return;
      emit(
        current.copyWith(
          items: [...current.items, ...next.items],
          pagination: next.pagination,
          isLoadingMore: false,
        ),
      );
    } on Failure {
      if (requestId != _firstPageRequestId || isClosed) return;
      emit(current.copyWith(isLoadingMore: false, loadMoreFailed: true));
    }
  }

  Future<void> _fetchFirstPage(ProviderFilter filter) async {
    final requestId = ++_firstPageRequestId;
    emit(ProvidersListLoading(filter: filter));
    try {
      final page = await _getProviders(
        filter: filter,
        page: 1,
        limit: _pageSize,
      );
      if (requestId != _firstPageRequestId || isClosed) return;
      emit(
        ProvidersListSuccess(
          filter: filter,
          items: page.items,
          pagination: page.pagination,
        ),
      );
    } on Failure catch (failure) {
      if (requestId != _firstPageRequestId || isClosed) return;
      emit(ProvidersListFailure(filter: filter, failure: failure));
    }
  }

  /// Emits an arbitrary [state] directly — used only by the debug UI-state FAB
  /// (guarded by `kDebugMode`) to preview each screen state without touching
  /// data/network.
  void debugEmit(ProvidersListState state) => emit(state);

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
