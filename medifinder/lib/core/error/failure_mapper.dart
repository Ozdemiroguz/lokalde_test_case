import 'package:dio/dio.dart';
import 'package:medifinder/core/error/exceptions.dart';
import 'package:medifinder/core/error/failures.dart';

/// Translates low-level errors into domain [Failure]s.
///
/// This is the single boundary where `dio` (and our own exceptions) are turned
/// into transport-agnostic failures. Lives in the data-facing error layer and
/// is called from repository `catch` blocks, so `dio` never leaks upward.
Failure mapErrorToFailure(Object error) {
  if (error is DioException) return _mapDioException(error);
  if (error is NotFoundException) return const NotFoundFailure();
  if (error is DataSourceException) return const ServerFailure();
  return const UnknownFailure();
}

Failure _mapDioException(DioException e) {
  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutFailure(),
    DioExceptionType.connectionError => const NetworkFailure(),
    DioExceptionType.badResponse =>
      e.response?.statusCode == 404
          ? const NotFoundFailure()
          : const ServerFailure(),
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => const UnknownFailure(),
  };
}
