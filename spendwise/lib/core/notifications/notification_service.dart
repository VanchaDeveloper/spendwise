/// Abstraction over platform notifications.
///
/// Nothing above this interface (use cases, blocs) ever imports
/// `flutter_local_notifications` directly — they depend on this contract,
/// so the threshold-checking logic can be unit tested with a fake/mock
/// implementation instead of a real platform channel.
abstract class NotificationService {
  Future<void> initialize();

  Future<void> showBudgetAlert({
    required int id,
    required String title,
    required String body,
  });
}
