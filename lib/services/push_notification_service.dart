import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PushNotificationService {
  StreamSubscription<String>? _tokenRefreshSubscription;

  Future<void> registerDevice(String householdId) async {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        debugPrint('Разрешение на уведомления не получено');
        return;
      }

      _tokenRefreshSubscription?.cancel();

      _tokenRefreshSubscription = messaging.onRegistered.listen(
        (installationId) => _saveInstallationId(
          installationId,
          householdId,
        ),
        onError: (Object error) {
          debugPrint('Ошибка получения Firebase Installation ID: $error');
        },
      );

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final apnsToken = await messaging.getAPNSToken();

        if (apnsToken == null) {
          debugPrint('APNs-токен пока недоступен');
          return;
        }
      }

      await messaging.register();
    } catch (error) {
      debugPrint('Ошибка регистрации уведомлений: $error');
    }
  }

  Future<void> _saveInstallationId(
    String installationId,
    String householdId,
  ) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) return;

      final now = DateTime.now().toUtc().toIso8601String();

      await Supabase.instance.client.from('device_tokens').upsert({
        'user_id': user.id,
        'household_id': householdId,
        'firebase_installation_id': installationId,
        'platform':
            defaultTargetPlatform == TargetPlatform.android ? 'android' : 'ios',
        'updated_at': now,
        'last_seen_at': now,
      }, onConflict: 'firebase_installation_id');
    } catch (error) {
      debugPrint('Ошибка сохранения идентификатора устройства: $error');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
  }
}
