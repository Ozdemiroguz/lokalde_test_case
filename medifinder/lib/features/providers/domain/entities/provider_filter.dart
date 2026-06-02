import 'package:medifinder/features/providers/domain/entities/healthcare_provider.dart';
import 'package:medifinder/core/enums/provider_category.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/core/enums/provider_sort.dart';

const Object _unset = Object();

/// Criteria used to filter (and order) the provider list.
///
/// All facets are optional; an empty/null facet means "no constraint on this
/// dimension". The free-text [query] matches the provider name. [categories]
/// is multi-select with OR semantics. [sort] is a view concern (ordering), not
/// a constraint, so it doesn't count towards [activeCount].
class ProviderFilter {
  const ProviderFilter({
    this.query = '',
    this.country,
    this.city,
    this.categories = const {},
    this.kind,
    this.minRating,
    this.sort = ProviderSort.relevance,
  });

  const ProviderFilter.empty() : this();

  /// Free-text search over the provider name (from the list screen's search).
  final String query;

  final String? country;
  final String? city;

  /// Multi-select specialties/departments. A provider matches when it satisfies
  /// ANY of these (OR). Empty means "any category".
  final Set<ProviderCategory> categories;

  /// Restrict to doctors or organizations. Null means "any kind".
  final ProviderKind? kind;

  /// Minimum average rating. Providers below it (or unrated) are excluded.
  final double? minRating;

  /// Result ordering.
  final ProviderSort sort;

  /// Whether any constraint beyond the free-text query is active.
  bool get hasActiveFacets =>
      country != null ||
      city != null ||
      categories.isNotEmpty ||
      kind != null ||
      minRating != null;

  /// Whether the user has narrowed results at all (search text or any facet).
  /// Used to tell an empty result "no matches for your search/filter" apart
  /// from "there's simply no data".
  bool get hasAnyCriteria => query.trim().isNotEmpty || hasActiveFacets;

  /// Number of active constraints (for the filter badge). Sort is excluded — it
  /// orders results rather than narrowing them. Each selected category counts.
  int get activeCount =>
      (country != null ? 1 : 0) +
      (city != null ? 1 : 0) +
      categories.length +
      (kind != null ? 1 : 0) +
      (minRating != null ? 1 : 0);

  /// Returns true if [provider] satisfies every active constraint.
  bool matches(HealthcareProvider provider) {
    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isNotEmpty &&
        !provider.name.toLowerCase().contains(trimmedQuery)) {
      return false;
    }
    if (country != null && provider.country != country) return false;
    if (city != null && provider.city != city) return false;
    if (kind != null && provider.kind != kind) return false;
    if (categories.isNotEmpty && !_matchesCategories(provider)) return false;
    if (minRating != null &&
        (provider.rating == null || provider.rating! < minRating!)) {
      return false;
    }
    return true;
  }

  /// OR over the selected categories. A [Doctor] matches when its specialty is
  /// selected; an [Organization] matches when any of its departments is.
  bool _matchesCategories(HealthcareProvider provider) {
    return switch (provider) {
      Doctor(:final category) => categories.contains(category),
      Organization(:final departments) => departments.any(categories.contains),
    };
  }

  ProviderFilter copyWith({
    String? query,
    Object? country = _unset,
    Object? city = _unset,
    Set<ProviderCategory>? categories,
    Object? kind = _unset,
    Object? minRating = _unset,
    ProviderSort? sort,
  }) {
    return ProviderFilter(
      query: query ?? this.query,
      country: country == _unset ? this.country : country as String?,
      city: city == _unset ? this.city : city as String?,
      categories: categories ?? this.categories,
      kind: kind == _unset ? this.kind : kind as ProviderKind?,
      minRating: minRating == _unset ? this.minRating : minRating as double?,
      sort: sort ?? this.sort,
    );
  }

  /// Returns a copy with [kind] set (or cleared with `null`). Used by the
  /// list's quick type chips. [query] and [sort] are preserved.
  ProviderFilter withKind(ProviderKind? kind) {
    return ProviderFilter(
      query: query,
      country: country,
      city: city,
      categories: categories,
      kind: kind,
      minRating: minRating,
      sort: sort,
    );
  }

  /// Toggles a single category in/out of the selection.
  ProviderFilter toggleCategory(ProviderCategory category) {
    final next = Set<ProviderCategory>.from(categories);
    if (!next.add(category)) next.remove(category);
    return copyWith(categories: next);
  }

  /// Clears every facet (keeps [query] and [sort], since those aren't facets).
  ProviderFilter clearFacets() {
    return ProviderFilter(query: query, sort: sort);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProviderFilter &&
          other.query == query &&
          other.country == country &&
          other.city == city &&
          _sameCategories(other.categories, categories) &&
          other.kind == kind &&
          other.minRating == minRating &&
          other.sort == sort;

  @override
  int get hashCode => Object.hash(
    query,
    country,
    city,
    Object.hashAllUnordered(categories),
    kind,
    minRating,
    sort,
  );

  static bool _sameCategories(
    Set<ProviderCategory> a,
    Set<ProviderCategory> b,
  ) {
    return a.length == b.length && a.containsAll(b);
  }
}
