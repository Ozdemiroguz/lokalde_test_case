import 'package:medifinder/features/providers/domain/entities/provider_filter.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';

/// Use case: fetch a page of providers matching a [ProviderFilter].
///
/// A thin domain entry point between the presentation layer and the
/// repository. Kept as a callable class so the Cubit depends on a single
/// intent (`GetProviders`) rather than the whole repository surface.
class GetProviders {
  const GetProviders(this._repository);

  final ProvidersRepository _repository;

  Future<ProviderPage> call({
    ProviderFilter filter = const ProviderFilter.empty(),
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getProviders(filter: filter, page: page, limit: limit);
  }
}
