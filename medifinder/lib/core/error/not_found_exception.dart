/// Thrown when a requested resource does not exist (e.g. provider id 404).
class NotFoundException implements Exception {
  const NotFoundException([this.message = 'Not found']);

  final String message;

  @override
  String toString() => 'NotFoundException: $message';
}
