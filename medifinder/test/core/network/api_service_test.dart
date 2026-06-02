import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/network/api_service.dart';

void main() {
  group('ApiService', () {
    test(
      'get returns typed response data and forwards query parameters',
      () async {
        final adapter = _StaticJsonAdapter({'ok': true});
        final dio = Dio()..httpClientAdapter = adapter;
        final service = ApiService(dio);

        final result = await service.get<Map<String, dynamic>>(
          '/providers',
          queryParameters: {'page': 2, 'kind': 'person'},
        );

        expect(result, {'ok': true});
        expect(adapter.lastOptions?.path, '/providers');
        expect(adapter.lastOptions?.queryParameters, {
          'page': 2,
          'kind': 'person',
        });
      },
    );

    test('getJson gives a JSON object to the parser', () async {
      final adapter = _StaticJsonAdapter({
        'provider': {'id': 'p01'},
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final service = ApiService(dio);

      final id = await service.getJson<String>(
        '/providers/p01',
        parser: (json) =>
            (json['provider'] as Map<String, dynamic>)['id'] as String,
      );

      expect(id, 'p01');
    });

    test('getJson fails fast when the body is not a JSON object', () async {
      final adapter = _StaticJsonAdapter(['not', 'an', 'object']);
      final dio = Dio()..httpClientAdapter = adapter;
      final service = ApiService(dio);

      expect(
        () => service.getJson<String>('/providers', parser: (_) => 'unused'),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.unknown)
              .having((e) => e.error, 'wrapped error', isA<TypeError>()),
        ),
      );
    });
  });
}

class _StaticJsonAdapter implements HttpClientAdapter {
  _StaticJsonAdapter(this.payload);

  final Object? payload;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      options.responseType == ResponseType.plain ? '$payload' : _json(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

String _json(Object? value) {
  if (value == null) return 'null';
  if (value is String) return '"$value"';
  if (value is num || value is bool) return '$value';
  if (value is List) return '[${value.map(_json).join(',')}]';
  if (value is Map) {
    return '{${value.entries.map((e) => '${_json(e.key)}:${_json(e.value)}').join(',')}}';
  }
  throw UnsupportedError('Unsupported JSON test payload: $value');
}
