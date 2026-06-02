import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medifinder/core/pagination/pagination_info.dart';

part 'pagination_meta_dto.freezed.dart';
part 'pagination_meta_dto.g.dart';

/// Typed parser for pagination metadata from list endpoints.
///
/// Expected envelope fields are `page`, `limit`, `total`, `hasMore`; all
/// optional. `hasMore`, when absent, is derived from page/limit/total in
/// [toDomain].
@Freezed(toJson: false)
abstract class PaginationMetaDto with _$PaginationMetaDto {
  const PaginationMetaDto._();

  const factory PaginationMetaDto({
    int? page,
    int? limit,
    int? total,
    bool? hasMore,
  }) = _PaginationMetaDto;

  factory PaginationMetaDto.fromJson(Map<String, dynamic> json) =>
      _$PaginationMetaDtoFromJson(json);

  PaginationInfo toDomain({int fallbackLimit = 20}) {
    final p = math.max(page ?? 1, 1);
    final l = math.max(limit ?? fallbackLimit, 1);
    return PaginationInfo(
      page: p,
      limit: l,
      total: total,
      hasMore: hasMore ?? _deriveHasMore(p, l, total),
    );
  }

  static bool _deriveHasMore(int page, int limit, int? total) {
    if (total == null) return false;
    return page * limit < total;
  }
}
