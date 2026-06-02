import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/features/providers/data/dto/paginated_response/paginated_response_dto.dart';

void main() {
  group('PaginatedResponseDto', () {
    test('maps API pagination metadata to domain pagination info', () {
      final dto = PaginatedResponseDto.fromJson({
        'items': const [],
        'page': 2,
        'limit': 20,
        'total': 45,
      });

      final page = dto.toPage();

      expect(page.items, isEmpty);
      expect(page.pagination.page, 2);
      expect(page.pagination.limit, 20);
      expect(page.pagination.total, 45);
      expect(page.pagination.hasMore, isTrue);
      expect(page.pagination.nextPage, 3);
    });

    test('prefers explicit hasMore when backend sends it', () {
      final dto = PaginatedResponseDto.fromJson({
        'items': const [],
        'page': 2,
        'limit': 20,
        'total': 45,
        'hasMore': false,
      });

      expect(dto.toPage().pagination.hasMore, isFalse);
    });
  });
}
