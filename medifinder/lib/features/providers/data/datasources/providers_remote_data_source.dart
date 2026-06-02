import 'package:medifinder/features/providers/data/dto/paginated_response/paginated_response_dto.dart';
import 'package:medifinder/features/providers/data/dto/provider/provider_dto.dart';

/// Talks to the provider API through the app-wide [ApiService].
///
/// This is the only place that knows provider endpoint shapes and query
/// parameters. It returns DTOs, not entities. Transport errors bubble up and are
/// mapped to domain failures in the repository.
abstract interface class ProvidersRemoteDataSource {
  Future<PaginatedResponseDto> searchProviders({
    required int page,
    required int limit,
    String? query,
    String? country,
    String? city,
    List<String> categories,
    String? kind,
    double? minRating,
    String? sort,
  });

  Future<ProviderDto> getProviderById(String id);
}
