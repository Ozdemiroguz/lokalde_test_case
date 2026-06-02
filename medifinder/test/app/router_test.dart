import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medifinder/app/router.dart';
import 'package:medifinder/app/routes.dart';

void main() {
  group('onGenerateRoute', () {
    test('returns null for detail route with invalid arguments', () {
      final route = onGenerateRoute(
        const RouteSettings(name: Routes.detail, arguments: null),
      );

      expect(route, isNull);
    });
  });
}
