import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medifinder/features/providers/data/dto/pagination_meta/pagination_meta_dto.dart';
import 'package:medifinder/features/providers/data/dto/provider/provider_dto.dart';
import 'package:medifinder/features/providers/domain/entities/provider_page.dart';

part 'paginated_response_dto.freezed.dart';

/// Parses the paginated list envelope returned by the (mock) search endpoint:
/// `{ items: [...], page, limit, total, hasMore }`.
///
/// The pagination fields live at the envelope root (not a nested object), so
/// `fromJson` reads [items] tolerantly and builds [pagination] from the same
/// root map via [PaginationMetaDto.fromJson]. `toPage` maps to the domain
/// [ProviderPage].
@freezed
abstract class PaginatedResponseDto with _$PaginatedResponseDto {
  const PaginatedResponseDto._();

  const factory PaginatedResponseDto({
    required List<ProviderDto> items,
    required PaginationMetaDto pagination,
  }) = _PaginatedResponseDto;

  factory PaginatedResponseDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(ProviderDto.fromJson)
              .toList()
        : <ProviderDto>[];
    return PaginatedResponseDto(
      items: items,
      pagination: PaginationMetaDto.fromJson(json),
    );
  }

  ProviderPage toPage() {
    return ProviderPage(
      items: items.map((dto) => dto.toEntity()).toList(),
      pagination: pagination.toDomain(),
    );
  }
}
