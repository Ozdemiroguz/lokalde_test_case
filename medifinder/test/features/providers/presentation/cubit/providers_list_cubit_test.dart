import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/domain/usecases/get_providers.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/providers_list_state.dart';

void main() {
  group('ProvidersListCubit', () {
    blocTest<ProvidersListCubit, ProvidersListState>(
      'emits loading then success when the first page loads',
      build: () => ProvidersListCubit(
        GetProviders(
          _FakeProvidersRepository(
            pages: {
              1: _page(page: 1, items: [_provider('1')], hasMore: false),
            },
          ),
        ),
      ),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProvidersListLoading>(),
        isA<ProvidersListSuccess>()
            .having((state) => state.items, 'items', hasLength(1))
            .having((state) => state.page, 'page', 1)
            .having((state) => state.hasMore, 'hasMore', false),
      ],
    );

    blocTest<ProvidersListCubit, ProvidersListState>(
      'emits failure when the repository throws a Failure',
      build: () => ProvidersListCubit(
        GetProviders(_FakeProvidersRepository(failure: const NetworkFailure())),
      ),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProvidersListLoading>(),
        isA<ProvidersListFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );

    blocTest<ProvidersListCubit, ProvidersListState>(
      'appends the next page during load more',
      build: () => ProvidersListCubit(
        GetProviders(
          _FakeProvidersRepository(
            pages: {
              1: _page(page: 1, items: [_provider('1')], hasMore: true),
              2: _page(page: 2, items: [_provider('2')], hasMore: false),
            },
          ),
        ),
      ),
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
      },
      expect: () => [
        isA<ProvidersListLoading>(),
        isA<ProvidersListSuccess>().having(
          (state) => state.items.map((provider) => provider.id),
          'provider ids',
          ['1'],
        ),
        isA<ProvidersListSuccess>().having(
          (state) => state.isLoadingMore,
          'isLoadingMore',
          true,
        ),
        isA<ProvidersListSuccess>()
            .having(
              (state) => state.items.map((provider) => provider.id),
              'provider ids',
              ['1', '2'],
            )
            .having((state) => state.page, 'page', 2)
            .having((state) => state.hasMore, 'hasMore', false)
            .having((state) => state.isLoadingMore, 'isLoadingMore', false),
      ],
    );

    blocTest<ProvidersListCubit, ProvidersListState>(
      'does not refetch when applying the same successful filter',
      build: () {
        final repository = _FakeProvidersRepository(
          pages: {
            1: _page(page: 1, items: [_provider('1')], hasMore: false),
          },
        );
        return ProvidersListCubit(GetProviders(repository));
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.applyFilter(cubit.state.filter);
      },
      expect: () => [isA<ProvidersListLoading>(), isA<ProvidersListSuccess>()],
    );
  });
}

ProviderPage _page({
  required int page,
  required List<HealthcareProvider> items,
  required bool hasMore,
}) {
  return ProviderPage(
    items: items,
    pagination: PaginationInfo(page: page, limit: 20, hasMore: hasMore),
  );
}

HealthcareProvider _provider(String id) {
  return Doctor(
    id: id,
    name: 'Provider $id',
    category: ProviderCategory.cardiology,
    country: 'Turkey',
    city: 'Istanbul',
  );
}

class _FakeProvidersRepository implements ProvidersRepository {
  const _FakeProvidersRepository({this.pages = const {}, this.failure});

  final Map<int, ProviderPage> pages;
  final Failure? failure;

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) async {
    final error = failure;
    if (error != null) throw error;
    return pages[page] ?? _page(page: page, items: const [], hasMore: false);
  }

  @override
  Future<HealthcareProvider> getProviderById(String id) {
    throw UnimplementedError();
  }
}
