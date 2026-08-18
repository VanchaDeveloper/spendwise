/// Thrown by the data layer when a local-storage read/write fails.
///
/// Exceptions live only in the data layer. The repository implementation
/// is responsible for catching them and translating them into [Failure]s
/// before anything crosses into the domain layer.
class CacheException implements Exception {
  const CacheException([this.message = 'Local storage operation failed.']);
  final String message;
}
