import 'package:dio/dio.dart';

typedef JsonObject = Map<String, dynamic>;
typedef JsonParser<T> = T Function(JsonObject json);
typedef QueryParameters = Map<String, Object?>;

/// Generic app-wide HTTP service.
///
/// This class deliberately knows nothing about features, endpoints, DTOs, or
/// domain models. Feature data sources own endpoint shapes and response parsing;
/// this service only standardizes how HTTP requests are executed.
class ApiService {
  const ApiService(this._dio);

  final Dio _dio;

  Future<T> get<T>(String path, {QueryParameters? queryParameters}) async {
    final response = await _dio.get<T>(path, queryParameters: queryParameters);
    return response.data as T;
  }

  Future<T> getJson<T>(
    String path, {
    QueryParameters? queryParameters,
    required JsonParser<T> parser,
  }) async {
    final data = await get<JsonObject>(path, queryParameters: queryParameters);
    return parser(data);
  }

  Future<T> post<T>(
    String path, {
    Object? data,
    QueryParameters? queryParameters,
  }) async {
    final response = await _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
    );
    return response.data as T;
  }

  Future<T> put<T>(
    String path, {
    Object? data,
    QueryParameters? queryParameters,
  }) async {
    final response = await _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
    );
    return response.data as T;
  }

  Future<T> delete<T>(
    String path, {
    Object? data,
    QueryParameters? queryParameters,
  }) async {
    final response = await _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
    );
    return response.data as T;
  }
}
