/// Domain-level failures — the sealed set of things that can go wrong,
/// expressed in terms the whole app understands (not transport details).
///
/// Repositories translate low-level errors (`DioException`, exceptions) into
/// one of these via `failure_mapper.dart` and `throw` them; Cubits catch a
/// [Failure] and put it in their state; the UI maps it to an `ErrorType`
/// (`failure_x.dart`). Pure Dart, no `dio` import here, so the domain stays
/// transport-agnostic. Implements [Exception] so it can be thrown/caught
/// without an extra wrapper or a functional `Either` type.
sealed class Failure implements Exception {
  const Failure();
}

/// No connectivity / the request never reached a server.
class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The server responded with an error (5xx and other bad responses).
class ServerFailure extends Failure {
  const ServerFailure();
}

/// The request exceeded its time budget.
class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// The requested resource does not exist (404).
class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// Anything not covered above.
class UnknownFailure extends Failure {
  const UnknownFailure();
}
