import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:medifinder/core/network/network_cache_options.dart';
import 'package:medifinder/core/network/network_logging_interceptor.dart';
import 'package:medifinder/core/network/retry_interceptor.dart';

/// Builds the configured [Dio] instance used by [ApiService].
///
/// The client is generic: timeouts, logging, cache and retry live here. Mock or
/// real transport concerns are injected by the composition root.
Dio buildDio({Iterable<Interceptor> additionalInterceptors = const []}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://mock.medifinder.local/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  dio.interceptors.add(RetryInterceptor(dio));
  dio.interceptors.add(const NetworkLoggingInterceptor());
  dio.interceptors.add(
    DioCacheInterceptor(options: NetworkCacheOptions.options),
  );
  dio.interceptors.addAll(additionalInterceptors);

  return dio;
}
