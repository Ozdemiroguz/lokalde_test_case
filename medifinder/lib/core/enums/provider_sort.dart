/// How the provider list is ordered.
///
/// [relevance] keeps the backend's natural order (no client sort). The others
/// are applied before pagination so the ordering is stable across pages.
enum ProviderSort {
  /// Default order as returned by the (mock) backend.
  relevance,

  /// Highest rating first; unrated providers sink to the bottom.
  ratingDesc,

  /// Alphabetical by name (A–Z).
  nameAsc,
}
