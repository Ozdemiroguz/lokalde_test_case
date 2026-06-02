import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';
import 'package:medifinder/features/providers/domain/usecases/get_provider_by_id.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_cubit.dart';
import 'package:medifinder/features/providers/presentation/cubit/provider_detail_state.dart';

void main() {
  group('ProviderDetailCubit', () {
    blocTest<ProviderDetailCubit, ProviderDetailState>(
      'emits loading then success with the loaded provider',
      build: () {
        final provider = _doctor('p01');
        return ProviderDetailCubit(
          GetProviderById(_FakeProvidersRepository(provider: provider)),
        );
      },
      act: (cubit) => cubit.load('p01'),
      expect: () => [
        isA<ProviderDetailLoading>(),
        isA<ProviderDetailSuccess>()
            .having((state) => state.provider.id, 'provider id', 'p01')
            .having((state) => state.provider, 'provider', isA<Doctor>()),
      ],
    );

    blocTest<ProviderDetailCubit, ProviderDetailState>(
      'emits not-found state when the repository throws NotFoundFailure',
      build: () => ProviderDetailCubit(
        GetProviderById(
          _FakeProvidersRepository(failure: const NotFoundFailure()),
        ),
      ),
      act: (cubit) => cubit.load('missing'),
      expect: () => [
        isA<ProviderDetailLoading>(),
        isA<ProviderDetailNotFound>(),
      ],
    );

    blocTest<ProviderDetailCubit, ProviderDetailState>(
      'keeps non-404 failures as ProviderDetailFailure',
      build: () => ProviderDetailCubit(
        GetProviderById(
          _FakeProvidersRepository(failure: const NetworkFailure()),
        ),
      ),
      act: (cubit) => cubit.load('p01'),
      expect: () => [
        isA<ProviderDetailLoading>(),
        isA<ProviderDetailFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );

    blocTest<ProviderDetailCubit, ProviderDetailState>(
      'does not let an older slow request override a newer detail result',
      build: () {
        return ProviderDetailCubit(
          GetProviderById(
            _DelayedProvidersRepository(
              delays: {
                'slow': const Duration(milliseconds: 40),
                'fast': Duration.zero,
              },
            ),
          ),
        );
      },
      act: (cubit) async {
        final slowLoad = cubit.load('slow');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await cubit.load('fast');
        await slowLoad;
      },
      skip: 1,
      expect: () => [
        isA<ProviderDetailSuccess>().having(
          (state) => state.provider.id,
          'provider id',
          'fast',
        ),
      ],
    );

    blocTest<ProviderDetailCubit, ProviderDetailState>(
      'debugEmit can surface a specific debug state without hitting repository',
      build: () => ProviderDetailCubit(
        GetProviderById(_FakeProvidersRepository(provider: _doctor('p01'))),
      ),
      act: (cubit) =>
          cubit.debugEmit(const ProviderDetailFailure(ServerFailure())),
      expect: () => [
        isA<ProviderDetailFailure>().having(
          (state) => state.failure,
          'failure',
          isA<ServerFailure>(),
        ),
      ],
    );
  });
}

Doctor _doctor(String id) {
  return Doctor(
    id: id,
    name: 'Dr. $id',
    country: 'Türkiye',
    city: 'İstanbul',
    category: ProviderCategory.cardiology,
  );
}

class _FakeProvidersRepository implements ProvidersRepository {
  const _FakeProvidersRepository({this.provider, this.failure});

  final HealthcareProvider? provider;
  final Failure? failure;

  @override
  Future<HealthcareProvider> getProviderById(String id) async {
    final error = failure;
    if (error != null) throw error;
    return provider ?? _doctor(id);
  }

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) {
    throw UnimplementedError();
  }
}

class _DelayedProvidersRepository implements ProvidersRepository {
  const _DelayedProvidersRepository({required this.delays});

  final Map<String, Duration> delays;

  @override
  Future<HealthcareProvider> getProviderById(String id) async {
    await Future<void>.delayed(delays[id] ?? Duration.zero);
    return _doctor(id);
  }

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) {
    throw UnimplementedError();
  }
}
