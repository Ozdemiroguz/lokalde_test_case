import 'package:flutter/material.dart';
import 'package:medifinder/app/routes.dart';
import 'package:medifinder/features/providers/presentation/provider_detail_args.dart';

/// Tracks provider detail routes so relation navigation can reuse an existing
/// detail screen instead of stacking duplicate doctor/hospital pages.
final providerDetailRouteObserver = ProviderDetailRouteObserver();

class ProviderDetailNavigation {
  const ProviderDetailNavigation._();

  static void open(BuildContext context, ProviderDetailArgs args) {
    final navigator = Navigator.of(context);
    if (providerDetailRouteObserver.contains(args.id)) {
      navigator.popUntil((route) => _isDetailRouteFor(route, args.id));
      return;
    }
    navigator.pushNamed(Routes.detail, arguments: args);
  }

  static bool _isDetailRouteFor(Route<dynamic> route, String id) {
    return detailIdFromSettings(route.settings) == id;
  }
}

class ProviderDetailRouteObserver extends NavigatorObserver {
  final List<String> _detailIds = [];

  bool contains(String id) => _detailIds.contains(id);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (detailIdFromSettings(route.settings) case final id?) {
      _detailIds.add(id);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (oldRoute != null) _remove(oldRoute);
    if (newRoute != null) {
      if (detailIdFromSettings(newRoute.settings) case final id?) {
        _detailIds.add(id);
      }
    }
  }

  void _remove(Route<dynamic> route) {
    if (detailIdFromSettings(route.settings) case final id?) {
      _detailIds.removeLastMatching(id);
    }
  }
}

String? detailIdFromSettings(RouteSettings settings) {
  if (settings.name != Routes.detail) return null;
  return switch (settings.arguments) {
    ProviderDetailArgs(:final id) => id,
    String id when id.trim().isNotEmpty => id,
    _ => null,
  };
}

extension _DetailStackX on List<String> {
  void removeLastMatching(String value) {
    for (var i = length - 1; i >= 0; i--) {
      if (this[i] == value) {
        removeAt(i);
        return;
      }
    }
  }
}
