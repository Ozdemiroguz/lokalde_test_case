import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// App-wide HTTP cache defaults.
///
/// Cache is owned by the Dio layer, not by repositories or DTO parsing. That
/// keeps domain/data contracts clean and lets generated clients such as
/// Retrofit reuse the exact same cache behavior through the shared Dio.
abstract final class NetworkCacheOptions {
  NetworkCacheOptions._();

  /// The shared cache store. Exposed so the dev mock-scenario switch can clear
  /// it — otherwise a previously cached success would mask the error / empty /
  /// slow scenarios (via `hitCacheOnNetworkFailure` / `hitCacheOnErrorCodes`).
  static final CacheStore store = MemCacheStore();

  static final CacheOptions options = CacheOptions(
    store: store,
    policy: CachePolicy.request,
    hitCacheOnErrorCodes: const [500, 502, 503, 504],
    hitCacheOnNetworkFailure: true,
    maxStale: const Duration(days: 1),
    priority: CachePriority.normal,
    allowPostMethod: false,
  );
}
