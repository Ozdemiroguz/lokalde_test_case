import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';

/// Use case: fetch a single provider by id (for the detail screen).
///
/// Throws `NotFoundFailure` when no provider matches, letting the detail
/// Cubit surface a dedicated "not found" state.
class GetProviderById {
  const GetProviderById(this._repository);

  final ProvidersRepository _repository;

  Future<HealthcareProvider> call(String id) {
    return _repository.getProviderById(id);
  }
}
