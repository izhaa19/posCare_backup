import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import '../ApiService.dart';
import 'SessionManager.dart';

// Handler untuk notifikasi saat app di background/terminated
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Tidak perlu inisialisasi Firebase lagi karena sudah di main.dart
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'poscare_max_importance',
    'Notifikasi posCare',
    description: 'Notifikasi jadwal dan informasi posyandu',
    importance: Importance.max,
    enableVibration: true,
    playSound: true,
  );

  Future<void> init() async {
    // Setup local notifications
    await _localNotif
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _localNotif.initialize(
      const InitializationSettings(android: androidSettings),
    );

    // Minta izin notifikasi
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Handler background
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handler saat app di foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });

    // Simpan token ke server
    await _saveTokenToServer();

    // Update token kalau berubah
    _fcm.onTokenRefresh.listen((newToken) async {
      await _updateToken(newToken);
    });
  }

  Future<void> _saveTokenToServer() async {
    try {
      final token = await _fcm.getToken();
      if (token == null) {
        debugPrint('FCM: getToken() mengembalikan null — izin notifikasi mungkin belum diberikan');
        return;
      }

      final session = SessionManager.getInstance();
      final userId = session.getUserId();
      if (userId == 0) {
        debugPrint('FCM: userId = 0, user belum login — skip simpan token');
        return;
      }

      debugPrint('FCM: Menyimpan token untuk userId=$userId, token=${token.substring(0, 20)}...');
      final api = ApiService();
      final response = await api.saveFcmToken(userId: userId, token: token);
      debugPrint('FCM: Response status=${response.statusCode}, data=${response.data}');
      debugPrint('FCM: Token berhasil disimpan ke server');
    } catch (e) {
      debugPrint('FCM: Gagal simpan token — $e');
    }
  }

  /// Dipanggil setelah login berhasil
  Future<void> saveToken() async {
    await _saveTokenToServer();
  }

  Future<void> _updateToken(String token) async {
    try {
      final session = SessionManager.getInstance();
      final userId = session.getUserId();
      if (userId == 0) return;

      final api = ApiService();
      await api.saveFcmToken(userId: userId, token: token);
    } catch (_) {}
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotif.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.max,
          icon: '@mipmap/ic_launcher',
          enableVibration: true,
          playSound: true,
          fullScreenIntent: true,
        ),
      ),
    );
  }
}
