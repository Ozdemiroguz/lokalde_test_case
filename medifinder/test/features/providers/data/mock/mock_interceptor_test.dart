import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/network/endpoints/providers_endpoints.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/core/network/mock_scenario.dart';
import 'package:medifinder/core/network/retry_interceptor.dart';
import 'package:medifinder/features/providers/data/dto/paginated_response/paginated_response_dto.dart';
import 'package:medifinder/features/providers/data/dto/provider/provider_dto.dart';
import 'package:medifinder/features/providers/data/mock/mock_interceptor.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';

/// End-to-end coverage of the fake backend: a real [Dio] with the
/// [MockInterceptor] over the real `assets/mock/providers.json`. This is the
/// one place the list/detail/filter/sort/pagination chain is exercised as a
/// whole (it caught the sort-casing regression).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Dio dio;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://mock'))
      ..interceptors.add(MockInterceptor(config: MockConfig()));
  });

  Future<PaginatedResponseDto> list(Map<String, dynamic> query) async {
    final res = await dio.get<dynamic>(
      ProvidersEndpoints.list,
      queryParameters: {'page': 1, 'limit': 100, ...query},
    );
    return PaginatedResponseDto.fromJson(res.data as Map<String, dynamic>);
  }

  group('MockInterceptor — list', () {
    test('returns providers parsed into doctors and organizations', () async {
      final page = (await list(const {})).toPage();
      expect(page.items, isNotEmpty);
      expect(page.items.whereType<Doctor>(), isNotEmpty);
      expect(page.items.whereType<Organization>(), isNotEmpty);
    });

    test('kind filter narrows to doctors only', () async {
      final page = (await list(const {'kind': 'doctor'})).toPage();
      expect(page.items, everyElement(isA<Doctor>()));
    });

    test('kind filter narrows to organizations only', () async {
      final page = (await list(const {'kind': 'organization'})).toPage();
      expect(page.items, everyElement(isA<Organization>()));
    });

    test('minRating excludes lower-rated/unrated', () async {
      final page = (await list(const {'minRating': 4.5})).toPage();
      expect(page.items, isNotEmpty);
      expect(page.items.every((p) => (p.rating ?? 0) >= 4.5), isTrue);
    });

    test(
      'sort=nameAsc orders by name (regression: case-sensitive param)',
      () async {
        final page = (await list(const {'sort': 'nameAsc'})).toPage();
        final names = page.items.map((p) => p.name.toLowerCase()).toList();
        final sorted = [...names]..sort();
        expect(names, sorted, reason: 'nameAsc must actually sort by name');
      },
    );

    test('sort=ratingDesc puts highest rating first, unrated last', () async {
      final page = (await list(const {'sort': 'ratingDesc'})).toPage();
      final ratings = page.items.map((p) => p.rating).toList();
      final rated = ratings.whereType<double>().toList();
      final descending = [...rated]..sort((a, b) => b.compareTo(a));
      expect(rated, descending, reason: 'ratingDesc must sort by rating desc');
      // Unrated providers sink to the end.
      final firstNullIndex = ratings.indexOf(null);
      if (firstNullIndex != -1) {
        expect(ratings.sublist(firstNullIndex).every((r) => r == null), isTrue);
      }
    });

    test('pagination: page size is respected and hasMore is set', () async {
      final res = await dio.get<dynamic>(
        ProvidersEndpoints.list,
        queryParameters: {'page': 1, 'limit': 5},
      );
      final page = PaginatedResponseDto.fromJson(
        res.data as Map<String, dynamic>,
      ).toPage();
      expect(page.items.length, 5);
      expect(page.pagination.hasMore, isTrue);
    });

    test('empty scenario yields no items', () async {
      final emptyDio = Dio(BaseOptions(baseUrl: 'https://mock'))
        ..interceptors.add(
          MockInterceptor(config: MockConfig(scenario: MockScenario.empty)),
        );
      final res = await emptyDio.get<dynamic>(
        ProvidersEndpoints.list,
        queryParameters: const {'page': 1, 'limit': 20},
      );
      final page = PaginatedResponseDto.fromJson(
        res.data as Map<String, dynamic>,
      ).toPage();
      expect(page.items, isEmpty);
    });

    test('query parser tolerates list and numeric query values', () async {
      final page = (await list({
        'categories': ['cardiology', 'neurology'],
        'minRating': 4.5,
        'page': 1,
        'limit': 100,
      })).toPage();

      expect(page.items, isNotEmpty);
      expect(page.items.every((p) => (p.rating ?? 0) >= 4.5), isTrue);
      expect(
        page.items.every((p) {
          return switch (p) {
            Doctor(:final category) => {
              'cardiology',
              'neurology',
            }.contains(category.name),
            Organization(:final departments) => departments.any(
              (d) => {'cardiology', 'neurology'}.contains(d.name),
            ),
          };
        }),
        isTrue,
      );
    });

    test(
      'out-of-range page returns an empty slice with stable metadata',
      () async {
        final res = await dio.get<dynamic>(
          ProvidersEndpoints.list,
          queryParameters: {'page': 999, 'limit': 5},
        );
        final dto = PaginatedResponseDto.fromJson(
          res.data as Map<String, dynamic>,
        );
        final page = dto.toPage();

        expect(page.items, isEmpty);
        expect(page.pagination.page, 999);
        expect(page.pagination.limit, 5);
        expect(page.pagination.hasMore, isFalse);
        expect(page.pagination.total, greaterThan(0));
      },
    );
  });

  group('MockInterceptor — detail', () {
    test('returns a single enriched provider by id', () async {
      final res = await dio.get<dynamic>(ProvidersEndpoints.detail('p01'));
      final entity = ProviderDto.fromJson(
        res.data as Map<String, dynamic>,
      ).toEntity();
      expect(entity.id, 'p01');
      // Detail payload is enriched beyond the list row.
      expect(entity.hasRichDetail, isTrue);
    });

    test('an organization detail resolves its doctor roster', () async {
      final res = await dio.get<dynamic>(ProvidersEndpoints.detail('p04'));
      final org =
          ProviderDto.fromJson(res.data as Map<String, dynamic>).toEntity()
              as Organization;
      expect(org.doctors, isNotEmpty);
      expect(org.doctors.first.kind, ProviderKind.person);
    });

    test('unknown id returns 404', () async {
      expect(
        () => dio.get<dynamic>(ProvidersEndpoints.detail('does-not-exist')),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });
  });

  group('MockInterceptor — scenarios', () {
    test('networkError rejects with connectionError', () async {
      final errorDio = _scenarioDio(MockScenario.networkError);

      await expectLater(
        errorDio.get<dynamic>(ProvidersEndpoints.list),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
    });

    test('serverError rejects with a 500 badResponse', () async {
      final errorDio = _scenarioDio(MockScenario.serverError);

      await expectLater(
        errorDio.get<dynamic>(ProvidersEndpoints.list),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.response?.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('timeout rejects with receiveTimeout', () async {
      final errorDio = _scenarioDio(MockScenario.timeout);

      await expectLater(
        errorDio.get<dynamic>(ProvidersEndpoints.list),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.receiveTimeout,
          ),
        ),
      );
    });

    test(
      'flaky fails once but recovers when RetryInterceptor is installed',
      () async {
        final flakyConfig = MockConfig(scenario: MockScenario.flaky);
        final flakyDio = Dio(BaseOptions(baseUrl: 'https://mock'));
        flakyDio.interceptors.add(RetryInterceptor(flakyDio));
        flakyDio.interceptors.add(MockInterceptor(config: flakyConfig));

        final res = await flakyDio.get<dynamic>(
          ProvidersEndpoints.list,
          queryParameters: const {'page': 1, 'limit': 5},
        );
        final page = PaginatedResponseDto.fromJson(
          res.data as Map<String, dynamic>,
        ).toPage();

        expect(page.items, isNotEmpty);
      },
    );
  });
}

Dio _scenarioDio(MockScenario scenario) {
  return Dio(BaseOptions(baseUrl: 'https://mock'))
    ..interceptors.add(MockInterceptor(config: MockConfig(scenario: scenario)));
}
