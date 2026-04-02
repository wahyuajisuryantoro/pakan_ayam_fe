// lib/app/service/fcm_service.dart
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final StorageService _storageService;

  FCMService(this._storageService);

  Future<void> initialize() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      carPlay: false,
      criticalAlert: false,
      announcement: false,
    );

    if (kDebugMode) {
      print('FCM Permission status: ${settings.authorizationStatus}');
    }

    await getAndSaveFCMToken();

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      if (kDebugMode) {
        print('FCM Token updated: $newToken');
      }
      _storageService.saveFcmToken(newToken);
      updateTokenOnServer(newToken);
    });
  }

  // Mendapatkan dan menyimpan FCM token
 Future<String?> getAndSaveFCMToken() async {
  try {
    String? token = await _messaging.getToken();
    if (token != null) {
      await _storageService.saveFcmToken(token);
      if (kDebugMode) {
        print('FCM Token obtained: ${token.substring(0, 20)}...');
        print('Token saved to local storage');
      }
      bool serverUpdated = await updateTokenOnServer(token);
      if (kDebugMode) {
        print('Server update result: ${serverUpdated ? "SUCCESS" : "FAILED"}');
      }
    } else {
      if (kDebugMode) {
        print('Failed to get FCM token');
      }
    }
    return token;
  } catch (e) {
    if (kDebugMode) {
      print('Error getting FCM token: $e');
    }
    return null;
  }
}

Future<bool> updateTokenOnServer(String fcmToken) async {
  if (!_storageService.isLoggedIn()) {
    if (kDebugMode) {
      print('User not logged in, skipping token update');
    }
    return false;
  }

  String? authToken = _storageService.getToken();
  if (authToken == null) {
    if (kDebugMode) {
      print('Auth token not available');
    }
    return false;
  }
  try {
    final deviceInfo = await getDeviceInfo();  
    if (kDebugMode) {
    }  
    final requestBody = {
      'device_token': fcmToken,
      'device_type': deviceInfo['type'],
      'device_name': deviceInfo['name'],
    };
  
    if (kDebugMode) { 
    }
    final response = await http.post(
      Uri.parse('${BaseUrl.baseUrl}/update-fcm-token'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: json.encode(requestBody),
    );
    if (kDebugMode) { 
    }

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['success'] == true) {
        if (kDebugMode) {
        
        }
        return true;
      } else {
        if (kDebugMode) {
        
        }
        return false;
      }
    } else {
      if (kDebugMode) {

      }
      return false;
    }
  } catch (e) {
    if (kDebugMode) {
      print('Error updating FCM token: $e');
    }
    return false;
  }
}

  Future<Map<String, String>> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final Map<String, String> info = {
      'type': 'unknown',
      'name': 'Unknown Device',
    };

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        info['type'] = 'android';
        info['name'] = '${androidInfo.brand} ${androidInfo.model}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        info['type'] = 'ios';
        info['name'] = '${iosInfo.name} ${iosInfo.systemVersion}';
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting device info: $e');
      }
    }

    return info;
  }
}