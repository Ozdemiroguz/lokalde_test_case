import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medifinder/core/network/api_service.dart';

part 'providers_search_request_dto.freezed.dart';

/// Request model for `GET /providers`.
///
/// An outgoing model — freezed gives it value equality/copyWith, but there's no
/// `fromJson` (nothing parses it). [queryParameters] builds the query map by
/// hand because it has request-specific shaping: omit empty/null facets, join
/// multi-select [categories] into a comma-separated param, and include
/// [minRating] only when set.
@freezed
abstract class ProvidersSearchRequestDto with _$ProvidersSearchRequestDto {
  const ProvidersSearchRequestDto._();

  const factory ProvidersSearchRequestDto({
    required int page,
    required int limit,
    String? query,
    String? country,
    String? city,
    @Default(<String>[]) List<String> categories,
    String? kind,
    double? minRating,
    String? sort,
  }) = _ProvidersSearchRequestDto;

  QueryParameters get queryParameters {
    return {
      'page': page,
      'limit': limit,
      if (query != null && query!.isNotEmpty) 'q': query,
      'country': ?country,
      'city': ?city,
      if (categories.isNotEmpty) 'categories': categories.join(','),
      'kind': ?kind,
      if (minRating != null) 'minRating': minRating,
      'sort': ?sort,
    };
  }
}
