import 'package:medifinder/core/error/failures.dart';
import 'package:medifinder/core/ui_state/error_type.dart';

/// Maps a domain [Failure] to its presentation [ErrorType].
///
/// Kept out of the domain (the `Failure` types stay UI-agnostic) and out of
/// the widget layer (`ErrorType` stays free of domain imports). This extension
/// is the one place that bridges the two, used by Cubits/pages to feed
/// `AppErrorView`.
extension FailureX on Failure {
  ErrorType toErrorType() => switch (this) {
    NetworkFailure() => ErrorType.network,
    ServerFailure() => ErrorType.server,
    TimeoutFailure() => ErrorType.timeout,
    NotFoundFailure() => ErrorType.notFound,
    UnknownFailure() => ErrorType.unknown,
  };
}
