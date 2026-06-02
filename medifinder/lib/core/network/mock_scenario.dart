/// The scenario the fake backend should simulate for the next request(s).
enum MockScenario {
  /// Normal data with a short latency.
  success,

  /// Valid response but zero items (empty state).
  empty,

  /// Same as success but with a long delay (loading state is visible).
  slow,

  /// No connectivity (DioException.connectionError).
  networkError,

  /// Server responded 500 (DioException.badResponse).
  serverError,

  /// Request times out (DioException.receiveTimeout).
  timeout,

  /// Fails once, then succeeds on retry (exercises retry logic).
  flaky;

  /// Simulated network latency for this scenario.
  Duration get latency => switch (this) {
    MockScenario.slow => const Duration(seconds: 3),
    _ => const Duration(milliseconds: 400),
  };
}
