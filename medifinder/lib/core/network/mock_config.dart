/// Controls how the fake backend ([MockInterceptor]) behaves, so every UI
/// state (loading, empty, error, offline, retry…) can be exercised on demand —
/// from the Settings "developer" section or from tests.
library;

import 'package:medifinder/core/network/mock_scenario.dart';

/// Mutable holder injected (by reference) into the mock interceptor.
///
/// Changing [scenario] — e.g. from the Settings debug menu — affects all
/// subsequent requests. [shouldFailOnce] backs the `flaky` scenario: the first
/// attempt for a given path fails, the retry succeeds.
class MockConfig {
  MockConfig({this.scenario = MockScenario.success});

  MockScenario scenario;

  final Set<String> _failedOnce = <String>{};

  /// Returns true the first time it's called for [path], false afterwards.
  bool shouldFailOnce(String path) {
    if (_failedOnce.contains(path)) return false;
    _failedOnce.add(path);
    return true;
  }

  /// Clears the flaky tracking (call when switching scenarios).
  void reset() => _failedOnce.clear();
}
