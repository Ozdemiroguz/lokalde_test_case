import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';

/// State for the providers list screen.
///
/// A Dart 3 sealed hierarchy so the UI can switch exhaustively over the
/// top-level states (initial / loading / success / failure). All variants live
/// in this one file — required for sealed exhaustiveness.
sealed class ProvidersListState {
  const ProvidersListState({required this.filter});

  /// The active search + filter criteria, carried across states so the search
  /// box and filter badge stay in sync regardless of load status.
  final ProviderFilter filter;
}

/// Before the first load.
class ProvidersListInitial extends ProvidersListState {
  const ProvidersListInitial({super.filter = const ProviderFilter.empty()});
}

/// Full-screen loading: first load, or a new search/filter query.
class ProvidersListLoading extends ProvidersListState {
  const ProvidersListLoading({required super.filter});
}

/// Data loaded. `items` may be empty (→ empty state). Pagination info supports
/// infinite scroll: [hasMore], plus [isLoadingMore] / [loadMoreFailed] for the
/// append-at-bottom indicator.
class ProvidersListSuccess extends ProvidersListState {
  const ProvidersListSuccess({
    required super.filter,
    required this.items,
    required this.pagination,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<HealthcareProvider> items;
  final PaginationInfo pagination;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  bool get isEmpty => items.isEmpty;
  int get page => pagination.page;
  bool get hasMore => pagination.hasMore;
  int get nextPage => pagination.nextPage;

  ProvidersListSuccess copyWith({
    ProviderFilter? filter,
    List<HealthcareProvider>? items,
    PaginationInfo? pagination,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return ProvidersListSuccess(
      filter: filter ?? this.filter,
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

/// First load (or retry) failed. Carries the [failure] for the error view.
class ProvidersListFailure extends ProvidersListState {
  const ProvidersListFailure({required super.filter, required this.failure});

  final Failure failure;
}
