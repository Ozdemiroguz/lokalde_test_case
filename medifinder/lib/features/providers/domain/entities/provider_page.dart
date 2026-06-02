import 'package:medifinder/core/pagination/pagination_info.dart';
import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';

/// One page of provider results, as returned by a paginated search.
///
/// Carries the [items] of this page plus the [pagination] metadata (page,
/// limit, hasMore) the list cubit needs to drive infinite scroll.
class ProviderPage {
  const ProviderPage({required this.items, required this.pagination});

  final List<HealthcareProvider> items;
  final PaginationInfo pagination;
}
