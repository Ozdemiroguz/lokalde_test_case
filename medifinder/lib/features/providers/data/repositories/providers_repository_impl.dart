import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/error/failure_mapper.dart';
import 'package:medifinder/features/providers/data/datasources/providers_remote_data_source.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';

/// Concrete [ProvidersRepository] backed by the remote data source.
///
/// Its single extra responsibility over the data source is error translation:
/// it catches transport errors (`DioException`) and our exceptions and rethrows
/// them as domain [Failure]s via [mapErrorToFailure], so the domain/presentation
/// never see `dio`. DTOs are converted to entities here too.
class ProvidersRepositoryImpl implements ProvidersRepository {
  const ProvidersRepositoryImpl(this._remote);

  final ProvidersRemoteDataSource _remote;

  @override
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final dto = await _remote.searchProviders(
        page: page,
        limit: limit,
        query: filter.query,
        country: filter.country,
        city: filter.city,
        categories: filter.categories.map((c) => c.name).toList(),
        // The wire value for a person is 'doctor' (the API term); everything
        // else serializes 1:1 with the enum name.
        kind: switch (filter.kind) {
          null => null,
          ProviderKind.person => 'doctor',
          ProviderKind.organization => 'organization',
        },
        minRating: filter.minRating,
        sort: filter.sort.name,
      );
      return dto.toPage();
    } on Object catch (error) {
      throw mapErrorToFailure(error);
    }
  }

  @override
  Future<HealthcareProvider> getProviderById(String id) async {
    try {
      final dto = await _remote.getProviderById(id);
      return dto.toEntity();
    } on Object catch (error) {
      throw mapErrorToFailure(error);
    }
  }
}
