import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/core/network/retry_interceptor.dart';

void main() {
  group('RetryInterceptor', () {
    test(
      'retries retryable connection errors and resolves with the retry response',
      () async {
        final adapter = _SequenceAdapter([
          _AdapterStep.error(DioExceptionType.connectionError),
          _AdapterStep.success('{"ok":true}'),
        ]);
        final dio = Dio()..httpClientAdapter = adapter;
        dio.interceptors.add(RetryInterceptor(dio));

        final response = await dio.get<Map<String, dynamic>>('/providers');

        expect(response.data, {'ok': true});
        expect(adapter.calls, 2);
      },
    );

    test('does not retry non-retryable bad responses', () async {
      final adapter = _SequenceAdapter([
        _AdapterStep.error(DioExceptionType.badResponse, statusCode: 500),
        _AdapterStep.success('{"shouldNot":"run"}'),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio));

      await expectLater(
        dio.get<Map<String, dynamic>>('/providers'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.badResponse,
          ),
        ),
      );
      expect(adapter.calls, 1);
    });

    test('stops after the configured retry count', () async {
      final adapter = _SequenceAdapter([
        _AdapterStep.error(DioExceptionType.receiveTimeout),
        _AdapterStep.error(DioExceptionType.receiveTimeout),
        _AdapterStep.success('{"shouldNot":"run"}'),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio, retries: 1));

      await expectLater(
        dio.get<Map<String, dynamic>>('/providers'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.receiveTimeout,
          ),
        ),
      );
      expect(adapter.calls, 2);
    });
  });
}

class _SequenceAdapter implements HttpClientAdapter {
  _SequenceAdapter(this.steps);

  final List<_AdapterStep> steps;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final step = steps[calls++];
    if (step.type != null) {
      throw DioException(
        requestOptions: options,
        type: step.type!,
        response: step.statusCode == null
            ? null
            : Response<dynamic>(
                requestOptions: options,
                statusCode: step.statusCode,
              ),
      );
    }
    return ResponseBody.fromString(
      step.body!,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _AdapterStep {
  const _AdapterStep._({this.type, this.statusCode, this.body});

  factory _AdapterStep.error(DioExceptionType type, {int? statusCode}) {
    return _AdapterStep._(type: type, statusCode: statusCode);
  }

  factory _AdapterStep.success(String body) {
    return _AdapterStep._(body: body);
  }

  final DioExceptionType? type;
  final int? statusCode;
  final String? body;
}
