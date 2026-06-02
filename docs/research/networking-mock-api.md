# Flutter Networking: dio + Mock Interceptor (Fake Backend) — Best Practices (2024-2025)

> Araştırma notu — MediFinder case study için. Tarih: 2026-06-01.
> **Kararlar:** Gerçek API servis katmanı **`dio`** ile kurulur; arkasında gerçek backend yerine
> kendi yazdığımız **`MockInterceptor`** asset JSON'dan cevap döner (latency, status code,
> pagination, filtreleme, senaryolar). `http_mock_adapter` ve `dio_smart_retry` **eklenmez**
> (kendi interceptor + hand-rolled retry yeterli). DTO↔entity ayrımı, codegen yok.
> Bkz. [dependency-policy.md](dependency-policy.md). Kaynaklar dosya sonunda.

## Özet / yaklaşım (TL;DR)

- **`dio` (5.9.x)** ile gerçek bir `ApiClient` kur; `Dio` instance'ı `data/api/` altında izole. Domain
  katmanı **asla** `dio` import etmez → "gerçek proje gibi API servisi" hissi.
- **Sahte backend = kendi `MockInterceptor`'ın.** `onRequest` içinde `handler.resolve(Response(...))`
  ile istek gerçek ağa hiç çıkmadan `assets/mock/providers.json`'dan beslenir. Latency, status code,
  pagination, filtreleme hepsi burada.
- **`http_mock_adapter`** test için iyi ama runtime fake-backend için fazla; senaryolu/asset-backed
  ihtiyacına **kendi interceptor** daha iyi uyar; testte de aynı interceptor → ekstra paket yok.
- **Retry'ı hand-roll et** (`onError`'da 1 deneme). `dio_smart_retry` overkill; flaky tek denemede çözülür.
- **Senaryolar** `MockScenario` enum + tek mutable **config holder** (DI). In-app debug menü + test aynı yoldan.
- **En yalın paket seti: sadece `dio`.** ❌ http_mock_adapter, ❌ dio_smart_retry.

## Mimari & dio kurulumu

`dio` altyapı detayı → `data/` katmanı. Domain sadece `Entity` + `Failure` + abstract `Repository` görür.

```
lib/
  core/error/failures.dart
  data/
    api/
      api_client.dart          // Dio config + factory (buildDio)
      mock_interceptor.dart    // FAKE BACKEND
      mock_config.dart         // MockScenario + MockConfig
    dto/
      provider_dto.dart        // fromJson + toEntity (elle, codegen yok)
      paginated_response_dto.dart
    datasources/
      provider_remote_data_source.dart   // abstract + Impl (dio sarar)
    repositories/
      provider_repository_impl.dart       // DioException -> Failure map
  domain/
    entities/, repositories/ (dio-free), usecases/
```

```dart
// data/api/api_client.dart
Dio buildDio(MockConfig mockConfig) {
  final dio = Dio(BaseOptions(
    baseUrl: 'https://fake.local/api',          // sahte; ağa çıkmaz
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));
  dio.interceptors.add(RetryInterceptor(dio, retries: 1)); // mock'tan ÖNCE eklenir
  dio.interceptors.add(MockInterceptor(config: mockConfig)); // en son -> resolve ile kısa devre
  return dio;
}
```

```dart
// data/datasources/provider_remote_data_source.dart
abstract class ProviderRemoteDataSource {
  Future<PaginatedResponseDto> search({int page, int limit, String? q,
      String? country, String? city, String? category});
  Future<ProviderDto> getById(String id);
}

class ProviderRemoteDataSourceImpl implements ProviderRemoteDataSource {
  ProviderRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<PaginatedResponseDto> search({...}) async {
    final res = await _dio.get('/providers', queryParameters: {
      'page': page, 'limit': limit,
      if (q != null) 'q': q,
      if (country != null) 'country': country,
      if (city != null) 'city': city,
      if (category != null) 'category': category,
    });
    return PaginatedResponseDto.fromJson(res.data as Map<String, dynamic>);
  }
}
```
> dio 5.9.2 güncel; `connectTimeout`/`receiveTimeout` artık `Duration`.

## Mock interceptor (fake backend) — `handler.resolve`

dio interceptor: `onRequest`/`onResponse`/`onError`. Handler üç yol:
- **`handler.next(...)`** → zinciri devam ettir (gerçek isteğe doğru).
- **`handler.resolve(Response)`** → **ağa çıkmadan** custom Response ile başarı. *Fake backend'in kalbi.*
- **`handler.reject(DioException)`** → hata ile sonlandır (server-error/timeout/offline simülasyonu).

```dart
// data/api/mock_interceptor.dart
class MockInterceptor extends Interceptor {
  MockInterceptor({required this.config});
  final MockConfig config;
  List<dynamic>? _cache;

  Future<List<dynamic>> _load() async {
    _cache ??= jsonDecode(
      await rootBundle.loadString('assets/mock/providers.json'),
    ) as List<dynamic>;
    return _cache!;
  }

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    await Future<void>.delayed(config.scenario.latency);        // 1) latency

    switch (config.scenario) {                                   // 2) hata senaryoları
      case MockScenario.serverError:
        return handler.reject(DioException(requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 500)));
      case MockScenario.timeout:
        return handler.reject(DioException(requestOptions: options,
          type: DioExceptionType.receiveTimeout));
      case MockScenario.networkError:
        return handler.reject(DioException(requestOptions: options,
          type: DioExceptionType.connectionError));
      case MockScenario.flaky when config.shouldFailOnce(options.path):
        return handler.reject(DioException(requestOptions: options,
          type: DioExceptionType.connectionError));
      default: break;
    }

    final all = await _load();                                   // 3) success/empty -> resolve
    final path = options.path;

    if (path.startsWith('/providers/')) {                        // detail
      final id = path.split('/').last;
      final match = all.cast<Map<String, dynamic>>().where((e) => e['id'] == id).toList();
      if (match.isEmpty) {
        return handler.reject(DioException(requestOptions: options,  // 404
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 404)));
      }
      return handler.resolve(Response(requestOptions: options, statusCode: 200, data: match.first));
    }

    final body = _paginateAndFilter(all, options.queryParameters,
        empty: config.scenario == MockScenario.empty);
    return handler.resolve(Response(requestOptions: options, statusCode: 200, data: body));
  }
}
```
> Asset: `rootBundle.loadString` + `jsonDecode`; `_cache` ile bir kez okunur.

## Senaryolar & debug menü

```dart
enum MockScenario { success, empty, slow, networkError, serverError, timeout, flaky }

extension on MockScenario {
  Duration get latency => switch (this) {
    MockScenario.slow => const Duration(seconds: 3),
    _ => const Duration(milliseconds: 350),
  };
}

class MockConfig {
  MockScenario scenario = MockScenario.success;   // mutable, DI ile paylaşılır
  final Set<String> _failedOnce = {};
  bool shouldFailOnce(String path) {               // flaky: ilk deneme fail
    if (_failedOnce.contains(path)) return false;
    _failedOnce.add(path);
    return true;
  }
  void reset() => _failedOnce.clear();
}
```
- **Debug menü:** `MockConfig`'i DI ile ekrana ver; `DropdownButton<MockScenario>` ile `scenario` set et,
  `reset()` ile flaky sayacını sıfırla. Tek değişiklik tüm sonraki istekleri etkiler.
- **Test:** Aynı `MockConfig`'i `..scenario = MockScenario.serverError` kurup `buildDio(config)` → deterministik.
- **flaky:** retry ilk reject'ten sonra tekrar dener; 2. denemede `shouldFailOnce=false` → `resolve` (başarı).

## Pagination & server-side filtreleme simülasyonu

```dart
Map<String, dynamic> _paginateAndFilter(
    List<dynamic> all, Map<String, dynamic> qp, {bool empty = false}) {
  if (empty) return {'items': [], 'page': 1, 'limit': 0, 'total': 0, 'hasMore': false};

  Iterable<Map<String, dynamic>> rows = all.cast<Map<String, dynamic>>();
  String? f(String k) => (qp[k] as String?)?.toLowerCase();

  if (f('q') != null) rows = rows.where((e) => (e['name'] as String).toLowerCase().contains(f('q')!));
  if (f('country') != null) rows = rows.where((e) => (e['country'] as String?)?.toLowerCase() == f('country'));
  if (f('city') != null)    rows = rows.where((e) => (e['city'] as String?)?.toLowerCase() == f('city'));
  if (f('category') != null) rows = rows.where((e) => (e['category'] as String?)?.toLowerCase() == f('category'));

  final list = rows.toList();
  final page = int.tryParse('${qp['page']}') ?? 1;
  final limit = int.tryParse('${qp['limit']}') ?? 10;
  final start = (page - 1) * limit;
  final slice = start >= list.length ? const <Map<String, dynamic>>[]
      : list.sublist(start, (start + limit).clamp(0, list.length));

  return {'items': slice, 'page': page, 'limit': limit,
          'total': list.length, 'hasMore': start + limit < list.length};
}
```

```dart
// data/dto/paginated_response_dto.dart  (null-güvenli)
class PaginatedResponseDto {
  PaginatedResponseDto({required this.items, required this.page, required this.total, required this.hasMore});
  final List<ProviderDto> items;
  final int page, total;
  final bool hasMore;

  factory PaginatedResponseDto.fromJson(Map<String, dynamic> j) => PaginatedResponseDto(
    items: (j['items'] as List<dynamic>? ?? []).map((e) => ProviderDto.fromJson(e as Map<String, dynamic>)).toList(),
    page: j['page'] as int? ?? 1,
    total: j['total'] as int? ?? 0,
    hasMore: j['hasMore'] as bool? ?? false,
  );
}
```

## Hata yönetimi & Failure mapping

**`DioExceptionType` (dio 5.x):** connectionTimeout, sendTimeout, receiveTimeout, badCertificate,
badResponse, cancel, connectionError, unknown.

**Mapping nerede?** → **Repository-level try/catch (önerilen):** `DioException` → domain `Failure`
dönüşümü `RepositoryImpl`'de. Data istisnası domain'e sızmaz; `dio` import'u repository impl'de kalır.

```dart
Failure _mapFailure(DioException e) => switch (e.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.sendTimeout      => const TimeoutFailure(),
  DioExceptionType.connectionError  => const NetworkFailure(),   // offline
  DioExceptionType.badResponse      =>
      e.response?.statusCode == 404 ? const NotFoundFailure() : const ServerFailure(),
  DioExceptionType.cancel           => const CancelledFailure(),
  _                                 => const UnknownFailure(),
};
```

> Not: Projede domain genelinde `Either`/`fpdart` KULLANMIYORUZ (dependency-policy). Repository
> imzaları `Future<List<Entity>>` döner ve `DioException`'ı `try/catch` ile yakalayıp **sealed Failure**'a
> çevirerek (gerekiyorsa rethrow / Cubit'te state'e koyma) ilerler. Yukarıdaki `_mapFailure` mantığı aynen
> geçerli; sadece `Either` sarması yerine pure-Dart akış kullanılır.

## Retry & timeout

**Hand-rolled retry (önerilen)** — dio resmi örneğindeki `onError` + `fetch` deseni:
```dart
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.retries = 1});
  final Dio _dio; final int retries;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final attempt = (err.requestOptions.extra['attempt'] as int?) ?? 0;
    final retryable = err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.receiveTimeout;
    if (retryable && attempt < retries) {
      err.requestOptions.extra['attempt'] = attempt + 1;
      try {
        return handler.resolve(await _dio.fetch(err.requestOptions));
      } on DioException catch (e) {
        return handler.next(e);
      }
    }
    return handler.next(err);
  }
}
```
Flaky senaryosuna tam yeter. **Timeout** zaten `BaseOptions.connectTimeout/receiveTimeout` ile gelir.
`dio_smart_retry` (7.0.1) alternatif ama backoff/status listesi bu app'te gereksiz → **hand-roll**.

## Test

Aynı `MockInterceptor`'ı testte yeniden kullan (sıfır ekstra paket, production ile birebir):
```dart
test('serverError -> ServerFailure', () async {
  final config = MockConfig()..scenario = MockScenario.serverError;
  final repo = ProviderRepositoryImpl(ProviderRemoteDataSourceImpl(buildDio(config)));
  // repo.getProviders() -> ServerFailure beklenir (pure-Dart akışa göre throw/state)
});
```
`http_mock_adapter` (0.6.1, dev-only) alternatif: `DioAdapter(dio).onGet('/providers', (s)=>s.reply(200, fixture, delay:...))`.
Her state'i deterministik sür: `MockConfig` senaryosunu set et + `bloc_test` ile `expect: [Loading, Success/Empty/Failure]`.

## Paket kararı (minimum-package)

| Paket | Karar | Gerekçe |
|---|---|---|
| **`dio` 5.9.x** | ✅ **Al** | Gerçek client hissi; interceptor, BaseOptions timeout, DioException. Tek runtime ağ bağımlılığı. |
| **`http_mock_adapter` 0.6.1** | ❌ (opsiyonel dev-only) | Kendi `MockInterceptor` hem runtime fake backend hem testi karşılıyor; asset-backed + senaryo desteğini http_mock_adapter zarif sağlamıyor. |
| **`dio_smart_retry` 7.0.1** | ❌ | ~30 satır hand-rolled retry yeterli; flaky tek-deneme. Backoff/status over-engineering. |

**En yalın set: `dio` (+ mevcut flutter_bloc, easy_localization).**

## Bu app için öneri (concrete plan)

- **Interceptor sırası:** `RetryInterceptor` → `MockInterceptor`. Mock `resolve`/`reject` ettiği için ayrı
  `ErrorMappingInterceptor` gerekmez; mapping repository'de (`_mapFailure`).
- **Senaryolar:** `MockScenario` enum → `MockConfig` holder → DI inject → debug menü `Dropdown` + testte `..scenario=`.
- **Pagination/filter:** List ekranı `page/limit`; Filter `q/country/city/category`; Detail `/providers/{id}` → yoksa 404 → `NotFoundFailure`.
- **Hand-roll:** mock interceptor, retry (1), failure mapping, DTO fromJson/toEntity. **No-codegen.**
- **UI state eşlemesi:** loading (latency) / empty (`MockScenario.empty`) / error/server/offline/timeout
  (reject → Failure → error state + retry) / slow (3 sn) / flaky (retry sonrası success).

## Kaynaklar

- https://pub.dev/packages/dio — Resmi dio; **v5.9.2** (~3 ay önce). BaseOptions, InterceptorsWrapper, handler.resolve/next/reject, DioException, QueuedInterceptor.
- https://pub.dev/documentation/dio/latest/dio/DioExceptionType.html — Tüm hata tipleri (connection/send/receive timeout, badResponse, cancel, connectionError, unknown).
- https://pub.dev/documentation/dio/latest/dio/DioException-class.html — DioException yapısı (`type`/`response`/`message`).
- https://pub.dev/documentation/dio/latest/dio/Interceptor-class.html — Interceptor sözleşmesi; onRequest/onResponse/onError.
- https://pub.dev/packages/http_mock_adapter — **v0.6.1** (~2 yıl); test amaçlı DioAdapter, `onGet().reply(status, data, delay:)`. Dev-only.
- https://dev.to/lomsa/simulating-http-request-response-workflow-for-effective-testing-in-dart-flutter-via-http-mock-adapter-5eii — http_mock_adapter test rehberi.
- https://pub.dev/packages/dio_smart_retry — **v7.0.1** (MIT, dio ^5.7.0); RetryInterceptor, retryDelays, retryable statüler.
- https://medium.com/readytowork-org/dio-interceptors-in-flutter-e813f08c2017 — onRequest/onResponse/onError pratiği (2024).
- https://medium.com/@mohammadjoumani/error-handling-in-flutter-a1dfe81a2e0 — DioException → domain hata mapping.
- https://medium.com/deviniti-technology-driven-blog/no-backend-no-problem-use-mock-data-for-any-flutter-project-cca3a80c6350 — Custom MockInterceptor ile asset JSON'dan Response üretme (rootBundle + jsonDecode + Response).
- https://github.com/cfug/dio/issues/2120 — Retry'lı isteklerde onError; hand-rolled retry'da `fetch` + `handler.resolve/next`.

> **Doğrulama notu:** `handler.resolve/next/reject` semantiği ve `DioExceptionType` değerleri resmî dio
> pub.dev README + Dart API enum sayfasından (dio 5.9.x) teyit edildi. http_mock_adapter 0.6.1 ve
> dio_smart_retry 7.0.1 sürüm/tarihleri pub.dev'den alındı.
