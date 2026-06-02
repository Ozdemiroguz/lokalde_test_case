import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:medifinder/core/network/endpoints/providers_endpoints.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/core/network/mock_scenario.dart';
import 'package:medifinder/features/providers/data/mock/mock_provider_response_factory.dart';

/// A dio [Interceptor] that fakes the backend.
///
/// Instead of hitting the network it reads `assets/mock/providers.json`, then
/// filters/paginates and shapes a response just like a real paginated search
/// API would — or fails, per the current [MockConfig.scenario]. Requests are
/// short-circuited with `handler.resolve` (success) or `handler.reject`
/// (errors), so they never leave the device.
///
/// Endpoints emulated:
///   GET ProvidersEndpoints.list?page=&limit=&q=&country=&city=&category=
///   GET ProvidersEndpoints.detail(id)
class MockInterceptor extends Interceptor {
  MockInterceptor({
    required this.config,
    this.assetPath = _defaultAsset,
    this.responseFactory = const MockProviderResponseFactory(),
  });

  static const _defaultAsset = 'assets/mock/providers.json';

  final MockConfig config;
  final String assetPath;
  final MockProviderResponseFactory responseFactory;

  List<Map<String, dynamic>>? _cache;

  Future<List<Map<String, dynamic>>> _loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cache = decoded.cast<Map<String, dynamic>>();
    return _cache!;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future<void>.delayed(config.scenario.latency);

    // Error scenarios → reject with the matching DioException.
    final failure = _failureFor(options);
    if (failure != null) return handler.reject(failure, true);

    final all = await _loadAll();
    final path = options.path;

    // Detail: GET /providers/{id}
    if (ProvidersEndpoints.isDetailPath(path)) {
      final id = ProvidersEndpoints.detailIdFromPath(path);
      final match = all.where((e) => e['id'] == id).toList();
      if (match.isEmpty) {
        return handler.reject(_dioError(options, statusCode: 404), true);
      }
      return handler.resolve(
        _ok(options, responseFactory.detailPayload(match.first, all)),
        true,
      );
    }

    // List: GET /providers
    final body = _paginateAndFilter(
      all,
      options.queryParameters,
      forceEmpty: config.scenario == MockScenario.empty,
    );
    return handler.resolve(_ok(options, body), true);
  }

  /// Returns a DioException to reject with, or null to proceed normally.
  DioException? _failureFor(RequestOptions options) {
    switch (config.scenario) {
      case MockScenario.serverError:
        return _dioError(options, statusCode: 500);
      case MockScenario.timeout:
        return DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        );
      case MockScenario.networkError:
        return DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      case MockScenario.flaky:
        if (config.shouldFailOnce(options.path)) {
          return DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        return null;
      case MockScenario.success:
      case MockScenario.empty:
      case MockScenario.slow:
        return null;
    }
  }

  /// A record matches a category filter when a doctor's `category` is one of
  /// [categories], or an organization lists any of them among its
  /// `departments` (OR semantics across the selected categories).
  bool _matchesCategories(Map<String, dynamic> e, Set<String> categories) {
    final own = '${e['category'] ?? ''}'.toLowerCase();
    if (own.isNotEmpty && categories.contains(own)) return true;
    final departments = e['departments'];
    if (departments is List) {
      return departments.any((d) => categories.contains('$d'.toLowerCase()));
    }
    return false;
  }

  /// Normalizes a record's kind to 'doctor' | 'organization' (mirrors the
  /// response factory's tolerance for missing/legacy `kind`).
  String _kindOf(Map<String, dynamic> e) {
    final kind = '${e['kind'] ?? ''}'.toLowerCase();
    if (kind == 'organization') return 'organization';
    if (kind == 'doctor') return 'doctor';
    final name = '${e['name'] ?? ''}'.toLowerCase();
    final facility =
        name.contains('hospital') ||
        name.contains('clinic') ||
        name.contains('center') ||
        name.contains('institute');
    return facility ? 'organization' : 'doctor';
  }

  /// Orders [items] in place per the `sort` param. `relevance` (or unknown)
  /// keeps the natural order; rated providers always precede unrated ones for
  /// `ratingDesc`.
  void _sort(List<Map<String, dynamic>> items, String? sort) {
    switch (sort) {
      case 'ratingDesc':
        items.sort((a, b) {
          final ra = (a['rating'] as num?)?.toDouble();
          final rb = (b['rating'] as num?)?.toDouble();
          if (ra == null && rb == null) return 0;
          if (ra == null) return 1; // unrated sinks
          if (rb == null) return -1;
          return rb.compareTo(ra);
        });
      case 'nameAsc':
        items.sort(
          (a, b) => '${a['name'] ?? ''}'.toLowerCase().compareTo(
            '${b['name'] ?? ''}'.toLowerCase(),
          ),
        );
      default:
        break; // relevance → natural order
    }
  }

  Response<dynamic> _ok(RequestOptions options, dynamic data) {
    return Response<dynamic>(
      requestOptions: options,
      statusCode: 200,
      data: data,
      headers: Headers.fromMap({
        'Cache-Control': const ['max-age=60'],
      }),
    );
  }

  DioException _dioError(RequestOptions options, {required int statusCode}) {
    return DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: statusCode,
      ),
    );
  }

  /// Applies q/country/city/categories/kind/minRating filters, orders by the
  /// `sort` param, then slices by page/limit, returning a
  /// `{items, page, limit, total, hasMore}` envelope.
  Map<String, dynamic> _paginateAndFilter(
    List<Map<String, dynamic>> all,
    Map<String, dynamic> qp, {
    bool forceEmpty = false,
  }) {
    final page = int.tryParse('${qp['page'] ?? 1}') ?? 1;
    final limit = int.tryParse('${qp['limit'] ?? 20}') ?? 20;

    if (forceEmpty) {
      return {
        'items': <dynamic>[],
        'page': page,
        'limit': limit,
        'total': 0,
        'hasMore': false,
      };
    }

    String? lower(String key) {
      final value = qp[key];
      if (value == null) return null;
      final raw = value is Iterable ? value.join(',') : '$value';
      return raw.trim().toLowerCase().nullIfEmpty;
    }

    final q = lower('q');
    final country = lower('country');
    final city = lower('city');
    final kind = lower('kind');
    final minRating = double.tryParse('${qp['minRating'] ?? ''}');
    final categories = (lower('categories') ?? '')
        .split(',')
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toSet();

    final filtered = all.where((e) {
      if (q != null && !'${e['name'] ?? ''}'.toLowerCase().contains(q)) {
        return false;
      }
      if (country != null && '${e['country'] ?? ''}'.toLowerCase() != country) {
        return false;
      }
      if (city != null && '${e['city'] ?? ''}'.toLowerCase() != city) {
        return false;
      }
      if (kind != null && _kindOf(e) != kind) {
        return false;
      }
      if (categories.isNotEmpty && !_matchesCategories(e, categories)) {
        return false;
      }
      if (minRating != null) {
        final rating = (e['rating'] as num?)?.toDouble();
        if (rating == null || rating < minRating) return false;
      }
      return true;
    }).toList();

    // Sort value is case-sensitive (e.g. 'nameAsc'), so read it raw — not via
    // lower(), which would lowercase it and miss the switch cases.
    final sortValue = qp['sort']?.toString().trim();
    _sort(filtered, sortValue);

    final start = (page - 1) * limit;
    final end = start + limit;
    final slice = start >= filtered.length
        ? const <Map<String, dynamic>>[]
        : filtered.sublist(start, end.clamp(0, filtered.length));

    return {
      'items': slice
          .map((e) => responseFactory.summaryPayload(e, all))
          .toList(),
      'page': page,
      'limit': limit,
      'total': filtered.length,
      'hasMore': end < filtered.length,
    };
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
