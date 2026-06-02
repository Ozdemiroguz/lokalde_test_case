/// Low-level exceptions thrown inside the data layer.
///
/// The data layer (data sources, mock interceptor) throws these or `dio`'s
/// `DioException`; the repository catches them and maps to domain [Failure]s.
/// They never reach the presentation layer.
library;

export 'data_source_exception.dart';
export 'not_found_exception.dart';
