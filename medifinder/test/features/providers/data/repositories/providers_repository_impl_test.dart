import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/organization_type.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/enums/provider_sort.dart';
import 'package:medifinder/core/error/exceptions.dart';
import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/features/providers/data/datasources/providers_remote_data_source.dart';
import 'package:medifinder/features/providers/data/dto/paginated_response/paginated_response_dto.dart';
import 'package:medifinder/features/providers/data/dto/pagination_meta/pagination_meta_dto.dart';
import 'package:medifinder/features/providers/data/dto/provider/provider_dto.dart';
import 'package:medifinder/features/providers/data/dto/provider_ref/provider_ref_dto.dart';
import 'package:medifinder/features/providers/data/repositories/providers_repository_impl.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';

void main() {
  group('ProvidersRepositoryImpl.getProviders', () {
    test('passes typed filter values as backend wire query params', () async {
      final remote = _FakeProvidersRemoteDataSource(
        searchResult: PaginatedResponseDto(
          items: [_doctorDto('p01')],
          pagination: const PaginationMetaDto(
            page: 2,
            limit: 10,
            total: 21,
            hasMore: true,
          ),
        ),
      );
      final repository = ProvidersRepositoryImpl(remote);

      final page = await repository.getProviders(
        filter: const ProviderFilter(
          query: 'skin',
          country: 'Türkiye',
          city: 'İstanbul',
          categories: {
            ProviderCategory.dermatology,
            ProviderCategory.cardiology,
          },
          kind: ProviderKind.person,
          minRating: 4.5,
          sort: ProviderSort.ratingDesc,
        ),
        page: 2,
        limit: 10,
      );

      expect(remote.lastSearchCall, isNotNull);
      expect(remote.lastSearchCall!.page, 2);
      expect(remote.lastSearchCall!.limit, 10);
      expect(remote.lastSearchCall!.query, 'skin');
      expect(remote.lastSearchCall!.country, 'Türkiye');
      expect(remote.lastSearchCall!.city, 'İstanbul');
      expect(remote.lastSearchCall!.categories, [
        ProviderCategory.dermatology.name,
        ProviderCategory.cardiology.name,
      ]);
      expect(remote.lastSearchCall!.kind, 'doctor');
      expect(remote.lastSearchCall!.minRating, 4.5);
      expect(remote.lastSearchCall!.sort, ProviderSort.ratingDesc.name);

      expect(page.items.single, isA<Doctor>());
      expect(page.pagination.page, 2);
      expect(page.pagination.limit, 10);
      expect(page.pagination.total, 21);
      expect(page.pagination.hasMore, isTrue);
    });

    test('maps organization DTOs into organization entities', () async {
      final repository = ProvidersRepositoryImpl(
        _FakeProvidersRemoteDataSource(
          searchResult: PaginatedResponseDto(
            items: [_organizationDto('o01')],
            pagination: const PaginationMetaDto(page: 1, limit: 20),
          ),
        ),
      );

      final page = await repository.getProviders(
        filter: const ProviderFilter.empty(),
      );

      final organization = page.items.single as Organization;
      expect(organization.id, 'o01');
      expect(organization.type, OrganizationType.hospital);
      expect(organization.departments, [
        ProviderCategory.cardiology,
        ProviderCategory.neurology,
      ]);
      expect(organization.doctors.single.id, 'd01');
    });
  });

  group('ProvidersRepositoryImpl.getProviderById', () {
    test('maps detail DTO into the right domain subtype', () async {
      final repository = ProvidersRepositoryImpl(
        _FakeProvidersRemoteDataSource(detailResult: _doctorDto('p42')),
      );

      final provider = await repository.getProviderById('p42');

      final doctor = provider as Doctor;
      expect(doctor.id, 'p42');
      expect(doctor.category, ProviderCategory.dermatology);
      expect(doctor.organization?.id, 'o01');
    });

    test('maps data-source not found errors to NotFoundFailure', () async {
      final repository = ProvidersRepositoryImpl(
        _FakeProvidersRemoteDataSource(detailError: const NotFoundException()),
      );

      expect(
        () => repository.getProviderById('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('maps Dio connection errors to NetworkFailure', () async {
      final repository = ProvidersRepositoryImpl(
        _FakeProvidersRemoteDataSource(
          searchError: DioException(
            requestOptions: RequestOptions(path: '/providers'),
            type: DioExceptionType.connectionError,
          ),
        ),
      );

      expect(
        () => repository.getProviders(filter: const ProviderFilter.empty()),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('maps Dio 404 errors to NotFoundFailure', () async {
      final repository = ProvidersRepositoryImpl(
        _FakeProvidersRemoteDataSource(
          detailError: DioException(
            requestOptions: RequestOptions(path: '/providers/missing'),
            type: DioExceptionType.badResponse,
            response: Response<void>(
              requestOptions: RequestOptions(path: '/providers/missing'),
              statusCode: 404,
            ),
          ),
        ),
      );

      expect(
        () => repository.getProviderById('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('maps data-source contract errors to ServerFailure', () async {
      final repository = ProvidersRepositoryImpl(
        _FakeProvidersRemoteDataSource(
          searchError: const DataSourceException('invalid payload'),
        ),
      );

      expect(
        () => repository.getProviders(filter: const ProviderFilter.empty()),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}

ProviderDto _doctorDto(String id) {
  return ProviderDto(
    id: id,
    name: 'Dr. $id',
    kind: ProviderKind.person,
    country: 'Türkiye',
    city: 'İstanbul',
    category: ProviderCategory.dermatology,
    rating: 4.8,
    experienceYears: 12,
    organizationId: 'o01',
    organization: const ProviderRefDto(
      id: 'o01',
      name: 'Istanbul Hospital',
      kind: ProviderKind.organization,
      orgType: OrganizationType.hospital,
      city: 'İstanbul',
    ),
    services: const ['Skin examination'],
  );
}

ProviderDto _organizationDto(String id) {
  return ProviderDto(
    id: id,
    name: 'Istanbul Hospital',
    kind: ProviderKind.organization,
    country: 'Türkiye',
    city: 'İstanbul',
    type: OrganizationType.hospital,
    departments: const [
      ProviderCategory.cardiology,
      ProviderCategory.neurology,
    ],
    doctorIds: const ['d01'],
    doctors: const [
      ProviderRefDto(
        id: 'd01',
        name: 'Dr. One',
        kind: ProviderKind.person,
        specialty: ProviderCategory.cardiology,
      ),
    ],
  );
}

class _SearchCall {
  const _SearchCall({
    required this.page,
    required this.limit,
    required this.categories,
    this.query,
    this.country,
    this.city,
    this.kind,
    this.minRating,
    this.sort,
  });

  final int page;
  final int limit;
  final String? query;
  final String? country;
  final String? city;
  final List<String> categories;
  final String? kind;
  final double? minRating;
  final String? sort;
}

class _FakeProvidersRemoteDataSource implements ProvidersRemoteDataSource {
  _FakeProvidersRemoteDataSource({
    this.searchResult,
    this.detailResult,
    this.searchError,
    this.detailError,
  });

  final PaginatedResponseDto? searchResult;
  final ProviderDto? detailResult;
  final Object? searchError;
  final Object? detailError;

  _SearchCall? lastSearchCall;

  @override
  Future<PaginatedResponseDto> searchProviders({
    required int page,
    required int limit,
    String? query,
    String? country,
    String? city,
    List<String> categories = const [],
    String? kind,
    double? minRating,
    String? sort,
  }) async {
    lastSearchCall = _SearchCall(
      page: page,
      limit: limit,
      query: query,
      country: country,
      city: city,
      categories: categories,
      kind: kind,
      minRating: minRating,
      sort: sort,
    );
    final error = searchError;
    if (error != null) throw error;
    return searchResult ??
        const PaginatedResponseDto(
          items: [],
          pagination: PaginationMetaDto(page: 1, limit: 20),
        );
  }

  @override
  Future<ProviderDto> getProviderById(String id) async {
    final error = detailError;
    if (error != null) throw error;
    return detailResult ?? _doctorDto(id);
  }
}
