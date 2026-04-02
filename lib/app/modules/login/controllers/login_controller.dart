import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/models/User.dart';
import 'package:pakan_ayam/app/service/fcm_service.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final FCMService _fcmService = Get.find<FCMService>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxBool obscurePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    // Pastikan FCM sudah diinisialisasi
    _fcmService.initialize();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  bool _validateEmail(String email) {
    // Regex untuk validasi email
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  bool _validatePassword(String password) {
    // Minimal 6 karakter
    return password.length >= 6;
  }

  Future<void> login() async {
    // Reset error message
    errorMessage.value = null;

    // Validasi email
    if (emailController.text.isEmpty) {
      Get.snackbar(
        'Validasi Gagal',
        'Email tidak boleh kosong',
        backgroundColor: AppColors.dangerLight,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (!_validateEmail(emailController.text.trim())) {
      Get.snackbar(
        'Validasi Gagal',
        'Format email tidak valid',
        backgroundColor: AppColors.dangerLight,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    // Validasi password
    if (passwordController.text.isEmpty) {
      Get.snackbar(
        'Validasi Gagal',
        'Password tidak boleh kosong',
        backgroundColor: AppColors.dangerLight,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (!_validatePassword(passwordController.text.trim())) {
      Get.snackbar(
        'Validasi Gagal',
        'Password minimal 6 karakter',
        backgroundColor: AppColors.dangerLight,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    // Set loading state
    isLoading.value = true;

    try {
      // Dapatkan FCM token
      String? fcmToken = await _fcmService.getAndSaveFCMToken();
      
      // Dapatkan informasi perangkat
      final deviceInfo = await _fcmService.getDeviceInfo();

      // Persiapkan data login
      Map<String, String> body = {
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
      };

      // Tambahkan FCM token jika tersedia
      if (fcmToken != null) {
        body['device_token'] = fcmToken;
        body['device_type'] = deviceInfo['type'] ?? 'unknown';
        body['device_name'] = deviceInfo['name'] ?? 'Unknown Device';
      }

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/login'),
        body: body,
      );
      
      if (kDebugMode) {
        print('Login response: ${response.body}');
      }
      
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        // Login berhasil
        await _storageService.saveToken(responseBody['token']);

        final user = User.fromJson(responseBody['user']);
        await _storageService.saveUserData(user);

        // Tampilkan snackbar sukses
        Get.snackbar(
          'Login Berhasil',
          'Selamat datang, ${user.name}',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );

        // Redirect berdasarkan role
        if (user.isAdmin) {
          Get.offAllNamed(Routes.HOME);
        } else {
          Get.offAllNamed(Routes.HOME_KARYAWAN);
        }
      } else {
        // Login gagal
        Get.snackbar(
          'Login Gagal',
          responseBody['message'] ?? 'Terjadi kesalahan saat login',
          backgroundColor: AppColors.dangerLight,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Login error: $e');
      }
      Get.snackbar(
        'Koneksi Gagal',
        'Periksa koneksi internet Anda',
        backgroundColor: AppColors.dangerLight,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
}