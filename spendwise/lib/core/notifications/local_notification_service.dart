import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:spendwise/core/notifications/notification_service.dart';

/// [NotificationService] backed by `flutter_local_notifications`.
///
/// Requires native setup that isn't part of this Dart-only delivery:
/// - Android: uses the default `@mipmap/ic_launcher` icon, which
///   `flutter create` already provides — no extra asset needed.
/// - Android 13+ (API 33+): notifications require a runtime permission,
///   requested in [initialize] below; safe to ignore on older versions.
/// - iOS: no extra Info.plist entries are required for local notifications.
class LocalNotificationService implements NotificationService {
  LocalNotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'budget_alerts';
  static const _channelName = 'Budget alerts';
  static const _channelDescription =
      'Alerts when you approach or exceed your monthly budget';

  @override
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _plugin.initialize(settings);

    try {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {
      // Older Android versions (and iOS, which is handled separately by the
      // OS) don't expose this call — safe to ignore.
    }
  }

  @override
  Future<void> showBudgetAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails());

    await _plugin.show(id, title, body, details);
  }
}
