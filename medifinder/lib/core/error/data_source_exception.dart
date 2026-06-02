/// Thrown when local/remote data can't be read or parsed.
class DataSourceException implements Exception {
  const DataSourceException([this.message = 'Data source error']);

  final String message;

  @override
  String toString() => 'DataSourceException: $message';
}
