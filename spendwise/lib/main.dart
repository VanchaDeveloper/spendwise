import 'package:flutter/material.dart';
import 'package:spendwise/app.dart';
import 'package:spendwise/core/di/injection_container.dart' as di;
import 'package:spendwise/core/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.initDependencies();
  await di.sl<NotificationService>().initialize();
  runApp(const SpendWiseApp());
}
