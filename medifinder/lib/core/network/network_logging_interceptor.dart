import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';

/// Debug-only compact network logger.
///
/// Logs one line per request and one line per response/error. Response payloads
/// are summarized instead of dumped, so logs stay readable while still showing
/// the important API behavior.
class NetworkLoggingInterceptor extends Interceptor {
  const NetworkLoggingInterceptor({
    this.enabled = kDebugMode,
    this.includeBodies = true,
    this.maxLineLength = 700,
  });

  final bool enabled;
  final bool includeBodies;
  final int maxLineLength;

  static const _logName = 'medifinder.network';
  static const _startedAtKey = 'network_log_started_at';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!enabled) return handler.next(options);

    options.extra[_startedAtKey] = DateTime.now();
    final body = includeBodies && options.data != null
        ? ' body=${_compactValue(options.data)}'
        : '';
    _write('=> ${options.method} ${_pathWithQuery(options)}$body');
    return handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (!enabled) return handler.next(response);

    final elapsed = _elapsed(response.requestOptions);
    final cache = _cacheSummary(response);
    final body = includeBodies && response.data != null
        ? ' ${_responseSummary(response.data)}'
        : '';
    _write(
      '<= ${response.statusCode ?? '-'} ${response.requestOptions.method} '
      '${_pathWithQuery(response.requestOptions)} ${elapsed}ms$cache$body',
    );
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (!enabled) return handler.next(err);

    final elapsed = _elapsed(err.requestOptions);
    final body = includeBodies && err.response?.data != null
        ? ' ${_responseSummary(err.response!.data)}'
        : '';
    _write(
      '<! ${err.response?.statusCode ?? err.type.name} '
      '${err.requestOptions.method} ${_pathWithQuery(err.requestOptions)} '
      '${elapsed}ms type=${err.type.name}$body',
      error: err,
    );
    return handler.next(err);
  }

  int _elapsed(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey];
    if (startedAt is! DateTime) return 0;
    return DateTime.now().difference(startedAt).inMilliseconds;
  }

  String _cacheSummary(Response<dynamic> response) {
    final cacheKey = response.extra[extraCacheKey];
    if (cacheKey == null) return '';

    final fromNetwork = response.extra[extraFromNetworkKey];
    final source = fromNetwork == false ? 'hit' : 'network';
    return ' cache=$source';
  }

  String _pathWithQuery(RequestOptions options) {
    final query = options.uri.query;
    return query.isEmpty ? options.path : '${options.path}?$query';
  }

  void _write(String message, {Object? error}) {
    developer.log(_truncate(message), name: _logName, error: error);
  }

  String _responseSummary(Object? data) {
    if (data is Map) {
      final items = data['items'];
      if (items is List) {
        final ids = items
            .take(3)
            .map((item) => item is Map ? item['id'] : null)
            .nonNulls
            .join(',');
        return 'items=${items.length}/${data['total'] ?? '?'} '
            'page=${data['page'] ?? '?'} hasMore=${data['hasMore'] ?? '?'} '
            'preview=[$ids]';
      }
      if (data.containsKey('id') || data.containsKey('name')) {
        return _providerSummary(data);
      }
    }
    if (data is List) return 'items=${data.length}';
    return 'body=${_compactValue(data)}';
  }

  String _providerSummary(Map<dynamic, dynamic> data) {
    final parts = [
      if (data.containsKey('id')) 'id=${data['id']}',
      if (data.containsKey('name'))
        'name="${_redactString('${data['name']}')}"',
      if (data.containsKey('category')) 'category=${data['category']}',
      if (data.containsKey('city')) 'city=${data['city']}',
      if (data.containsKey('services'))
        'services=${_listLength(data['services'])}',
      if (data.containsKey('languages'))
        'languages=${_listLength(data['languages'])}',
      if (data.containsKey('workingHours'))
        'hours=${_listLength(data['workingHours'])}',
    ];
    return parts.join(' ');
  }

  int? _listLength(Object? value) => value is List ? value.length : null;

  String _compactValue(Object? value) {
    final redacted = _redact(value);
    if (redacted is Map) {
      return redacted.entries
          .map((entry) => '${entry.key}=${entry.value}')
          .join(',');
    }
    if (redacted is List) return 'items=${redacted.length}';
    return '$redacted';
  }

  Object? _redact(Object? value) {
    if (value is Map) {
      return value.map((key, child) {
        final normalizedKey = '$key'.toLowerCase();
        if (_shouldRedactKey(normalizedKey)) return MapEntry(key, '***');
        return MapEntry(key, _redact(child));
      });
    }
    if (value is List) return value.map(_redact).toList(growable: false);
    if (value is String) return _redactString(value);
    return value;
  }

  bool _shouldRedactKey(String key) {
    return key.contains('authorization') ||
        key.contains('token') ||
        key.contains('password') ||
        key.contains('secret') ||
        key.contains('cookie') ||
        key == 'email' ||
        key == 'phone';
  }

  String _redactString(String value) {
    final withoutEmails = value.replaceAll(
      RegExp(r'[\w.\-]+@[\w.\-]+\.\w+'),
      '***@***',
    );
    return withoutEmails.replaceAll(
      RegExp(r'\+?\d[\d\s().-]{6,}\d'),
      '***phone***',
    );
  }

  String _truncate(String value) {
    if (value.length <= maxLineLength) return value;
    return '${value.substring(0, maxLineLength)}...';
  }
}
