import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';

/// Domain-level contract for accessing healthcare providers.
///
/// Lives in the domain layer (dependency inversion): the presentation layer
/// depends on this abstraction, the data layer implements it. On error,
/// implementations throw a [Failure] (already mapped from transport errors),
/// so callers (Cubits) just `catch (Failure)`.
abstract interface class ProvidersRepository {
  /// Returns the [page] of providers matching [filter] (server-side filtering
  /// + pagination is simulated by the mock backend). Throws a [Failure].
  Future<ProviderPage> getProviders({
    required ProviderFilter filter,
    int page = 1,
    int limit = 20,
  });

  /// Returns a single provider by [id]. Throws `NotFoundFailure` when missing,
  /// or another [Failure] on error.
  Future<HealthcareProvider> getProviderById(String id);
}
