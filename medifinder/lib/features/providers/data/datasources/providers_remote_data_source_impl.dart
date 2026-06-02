import 'package:medifinder/core/network/api_service.dart';
import 'package:medifinder/core/network/endpoints/providers_endpoints.dart';
import 'package:medifinder/features/providers/data/datasources/providers_remote_data_source.dart';
import 'package:medifinder/features/providers/data/dto/paginated_response/paginated_response_dto.dart';
import 'package:medifinder/features/providers/data/dto/provider/provider_dto.dart';
import 'package:medifinder/features/providers/data/dto/providers_search_request/providers_search_request_dto.dart';

class ProvidersRemoteDataSourceImpl implements ProvidersRemoteDataSource {
  const ProvidersRemoteDataSourceImpl(this._api);

  final ApiService _api;

  @override
  Future<PaginatedResponseDto> searchProviders({
    required int page,
    required int limit,
    String? query,
    String? country,
    String? city,
    List<String> categories = const [],
    String? kind,
    double? minRating,
    String? sort,
  }) async {
    final request = ProvidersSearchRequestDto(
      page: page,
      limit: limit,
      query: query,
      country: country,
      city: city,
      categories: categories,
      kind: kind,
      minRating: minRating,
      sort: sort,
    );

    return _api.getJson(
      ProvidersEndpoints.list,
      queryParameters: request.queryParameters,
      parser: PaginatedResponseDto.fromJson,
    );
  }

  @override
  Future<ProviderDto> getProviderById(String id) async {
    return _api.getJson(
      ProvidersEndpoints.detail(id),
      parser: ProviderDto.fromJson,
    );
  }
}
