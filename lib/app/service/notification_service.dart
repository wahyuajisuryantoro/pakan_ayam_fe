import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/routes/app_pages.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  static final AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Notifikasi Penting',
    description: 'Channel ini digunakan untuk notifikasi penting',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        handleNotificationTap(response.payload);
      },
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleForegroundMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationOpenedApp(message);
    });

    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        _handleInitialMessage(message);
      }
    });
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    if (kDebugMode) {
      print("Foreground Message Received: ${message.notification?.title}");
      print("Data: ${message.data}");
    }

    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      _flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            icon: '@mipmap/ic_launcher',
            color: AppColors.primary,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: json.encode(message.data),
      );
    }

    if (notification != null) {
      showInAppNotification(
        notification.title ?? 'Notifikasi Baru',
        notification.body ?? '',
        json.encode(message.data),
      );
    }
  }

  static void _handleNotificationOpenedApp(RemoteMessage message) {
    if (kDebugMode) {
      print("Notification opened app from background: ${message.notification?.title}");
      print("Data: ${message.data}");
    }
    
    handleNotificationTap(json.encode(message.data));
  }

  static void _handleInitialMessage(RemoteMessage message) {
    if (kDebugMode) {
      print("Notification opened app from terminated state: ${message.notification?.title}");
      print("Data: ${message.data}");
    }
    
    Future.delayed(const Duration(seconds: 1), () {
      handleNotificationTap(json.encode(message.data));
    });
  }

  static void handleNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;

    try {
      final data = json.decode(payload);
      if (data['type'] == 'penugasan') {
        final id = data['id'];
        Get.toNamed(Routes.TASK_DETAIL, arguments: {'taskId': id});
      } else if (data['type'] == 'notification') {
        Get.toNamed(Routes.NOTIFICATIONS);
      }
      
    } catch (e) {
      if (kDebugMode) {
        print("Error parsing notification payload: $e");
      }
    }
  }

  static void showInAppNotification(String title, String body, String? payload) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); 
            },
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); 
              if (payload != null) {
                handleNotificationTap(payload);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Lihat Detail', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  static Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: AppColors.primary,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }
}