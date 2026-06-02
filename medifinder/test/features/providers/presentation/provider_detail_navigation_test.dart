import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/app/routes.dart';
import 'package:medifinder/core/enums/provider_kind.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_args.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_navigation.dart';

void main() {
  group('detailIdFromSettings', () {
    test('extracts provider id from detail args or bare string', () {
      expect(
        detailIdFromSettings(
          const RouteSettings(
            name: Routes.detail,
            arguments: ProviderDetailArgs(id: 'p01'),
          ),
        ),
        'p01',
      );
      expect(
        detailIdFromSettings(
          const RouteSettings(name: Routes.detail, arguments: 'p02'),
        ),
        'p02',
      );
      expect(
        detailIdFromSettings(
          const RouteSettings(name: Routes.filter, arguments: 'p02'),
        ),
        isNull,
      );
    });
  });

  group('ProviderDetailRouteObserver', () {
    test('tracks detail route ids through push and pop', () {
      final observer = ProviderDetailRouteObserver();
      final route = MaterialPageRoute<void>(
        settings: const RouteSettings(
          name: Routes.detail,
          arguments: ProviderDetailArgs(id: 'p01', kind: ProviderKind.person),
        ),
        builder: (_) => const SizedBox.shrink(),
      );

      observer.didPush(route, null);
      expect(observer.contains('p01'), isTrue);

      observer.didPop(route, null);
      expect(observer.contains('p01'), isFalse);
    });

    test('tracks detail route ids through remove and replace', () {
      final observer = ProviderDetailRouteObserver();
      final first = _detailRoute('p01');
      final second = _detailRoute('p02');

      observer.didPush(first, null);
      observer.didPush(second, first);
      expect(observer.contains('p01'), isTrue);
      expect(observer.contains('p02'), isTrue);

      observer.didRemove(second, first);
      expect(observer.contains('p01'), isTrue);
      expect(observer.contains('p02'), isFalse);

      final replacement = _detailRoute('p03');
      observer.didReplace(newRoute: replacement, oldRoute: first);
      expect(observer.contains('p01'), isFalse);
      expect(observer.contains('p03'), isTrue);
    });
  });
}

MaterialPageRoute<void> _detailRoute(String id) {
  return MaterialPageRoute<void>(
    settings: RouteSettings(
      name: Routes.detail,
      arguments: ProviderDetailArgs(id: id, kind: ProviderKind.person),
    ),
    builder: (_) => const SizedBox.shrink(),
  );
}
