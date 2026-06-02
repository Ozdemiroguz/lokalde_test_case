/// Domain-level pagination metadata.
///
/// API envelopes can expose page, limit, total and hasMore in different
/// combinations. The UI/cubits should consume this stable model instead of
/// reading raw response fields or recomputing pagination ad hoc.
class PaginationInfo {
  const PaginationInfo({
    required this.page,
    required this.limit,
    required this.hasMore,
    this.total,
  });

  final int page;
  final int limit;
  final int? total;
  final bool hasMore;

  int get nextPage => page + 1;
}
