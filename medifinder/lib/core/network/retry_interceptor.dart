import 'package:dio/dio.dart';

/// Retries transient failures (connection/timeout) a small number of times.
///
/// Hand-rolled rather than pulling `dio_smart_retry` — the policy is tiny: on a
/// retryable error, re-issue the same request via `dio.fetch`, up to [retries]
/// times. This is what makes the `flaky` mock scenario recover (first attempt
/// fails, retry succeeds). Non-retryable errors (404, 500) pass straight
/// through.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.retries = 1});

  final Dio _dio;
  final int retries;

  static const _attemptKey = 'retry_attempt';

  bool _isRetryable(DioExceptionType type) =>
      type == DioExceptionType.connectionError ||
      type == DioExceptionType.connectionTimeout ||
      type == DioExceptionType.receiveTimeout ||
      type == DioExceptionType.sendTimeout;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra[_attemptKey] as int?) ?? 0;

    if (_isRetryable(err.type) && attempt < retries) {
      final options = err.requestOptions..extra[_attemptKey] = attempt + 1;
      try {
        final response = await _dio.fetch<dynamic>(options);
        return handler.resolve(response);
      } on DioException catch (e) {
        return handler.next(e);
      }
    }
    return handler.next(err);
  }
}
