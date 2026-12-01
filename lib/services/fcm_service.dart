import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('Pesan FCM diterima di background: ${message.messageId}');

  // Pesan notification akan ditampilkan otomatis oleh Android
  // ketika aplikasi berada di background.
  // Notifikasi lokal hanya digunakan untuk pesan data-only.
  if (message.notification == null) {
    await LocalNotificationService.initialize();

    final title = message.data['title']?.toString() ?? 'E-PKL';
    final body = message.data['body']?.toString() ?? '';

    if (body.isNotEmpty) {
      await LocalNotificationService.showNotification(
        id: message.hashCode,
        title: title,
        body: body,
      );
    }
  }
}

class FcmService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<String?> initialize({
    void Function(RemoteMessage message)? onMessageOpenedApp,
  }) async {
    // Inisialisasi notifikasi lokal.
    await LocalNotificationService.initialize();

    // Meminta izin notifikasi kepada pengguna.
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    // Menerima pesan ketika aplikasi sedang terbuka.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final title =
          message.notification?.title ??
          message.data['title']?.toString() ??
          'E-PKL';

      final body =
          message.notification?.body ?? message.data['body']?.toString() ?? '';

      if (body.isNotEmpty) {
        await LocalNotificationService.showNotification(
          id: message.hashCode,
          title: title,
          body: body,
        );
      }
    });

    // Menangani notifikasi ketika ditekan dari background.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onMessageOpenedApp?.call(message);
    });

    // Menangani kondisi aplikasi dibuka melalui notifikasi
    // setelah sebelumnya dalam keadaan terminated.
    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      onMessageOpenedApp?.call(initialMessage);
    }

    // Mengambil FCM token perangkat.
    return await _messaging.getToken();
  }

  // Mengambil token perangkat kapan saja diperlukan.
  static Future<String?> getDeviceToken() async {
    return await _messaging.getToken();
  }

  // Mendengarkan perubahan token perangkat.
  static Stream<String> get onTokenRefresh {
    return _messaging.onTokenRefresh;
  }
}
