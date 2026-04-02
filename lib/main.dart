import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pakan_ayam/app/service/fcm_service.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/service/notification_service.dart';

import 'app/routes/app_pages.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (kDebugMode) {
    print("=== Background Message Received ===");
    print("Message ID: ${message.messageId}");
    print("Title: ${message.notification?.title}");
    print("Body: ${message.notification?.body}");
    print("Data: ${message.data}");
    print("===================================");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await GetStorage.init();
  await initializeDateFormatting('id_ID', null);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  final storageService = Get.put(StorageService(), permanent: true);
  
  String initialRoute;
  if (storageService.isLoggedIn()) {
    final userRole = storageService.getUserRole();
    if (userRole == 'admin') {
      initialRoute = Routes.HOME;
    } else {
      initialRoute = Routes.HOME_KARYAWAN;
    }
  } else {
    initialRoute = Routes.LOGIN;
  }

  final fcmService = Get.put(FCMService(storageService), permanent: true);

  await fcmService.initialize();
  await NotificationService.initialize();
  
  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Application",
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    ),
  );
}