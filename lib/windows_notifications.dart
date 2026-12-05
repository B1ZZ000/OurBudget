import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class WindowsNotifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    if (defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }

    const settings = InitializationSettings(
      windows: WindowsInitializationSettings(
        appName: 'OurBudget',
        appUserModelId: 'OurBudget.Desktop.1',
        guid: '7c8f2d41-6b93-4a5e-9d12-8f31c6b7a205',
      ),
    );

    await _plugin.initialize(settings: settings);
  }

  static Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(),
    );
  }
}
