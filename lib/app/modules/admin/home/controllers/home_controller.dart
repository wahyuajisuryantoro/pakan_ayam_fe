import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/routes/app_pages.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class HomeController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  final isLoggingOut = RxBool(false);
  final isLoading = RxBool(false);
  final isLoadingDashboard = RxBool(false);

  final userName = RxString('');
  final userEmail = RxString('');
  final userRole = RxString('');
  final isAdmin = RxBool(false);
  final currentDate = RxString('');

  final totalKaryawan = RxString('0 orang');
  final totalPakan = RxString('0 jenis');
  final totalObat = RxString('0 jenis');
  final totalVaksin = RxString('0 jenis');
  final totalJadwal = RxString('0 jadwal');

  final notifications = RxList<Map<String, dynamic>>([]);
  final unreadNotifications = RxInt(0);

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _setCurrentDate();
    _fetchDashboardData();
  }

  void _loadUserData() {
    final user = _storageService.getUserData();
    if (user != null) {
      userName.value = user.name;
      userEmail.value = user.email;
      isAdmin.value = user.isAdmin;
      userRole.value = isAdmin.value ? 'Admin' : 'User';
    } else {
      userName.value = 'no data';
      userEmail.value = 'no data';
      isAdmin.value = true;
      userRole.value = 'no data';
    }
  }

  void _setCurrentDate() {
    final now = DateTime.now();
    final List<String> daysIndo = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ];
    final List<String> monthsIndo = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    final int dayOfWeek = now.weekday;
    currentDate.value =
        '${daysIndo[dayOfWeek - 1]}, ${now.day} ${monthsIndo[now.month - 1]} ${now.year}';
  }

  Future<void> _fetchDashboardData() async {
    isLoadingDashboard.value = true;

    try {
      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/admin/dashboard'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal memuat data dashboard: ${response.statusCode}');
      }

      final jsonData = json.decode(response.body);

      if (jsonData['success'] == true && jsonData['data'] != null) {
        final data = jsonData['data'];

        if (data['admin'] != null) {
          userName.value = data['admin']['name'] ?? '';
        }

        totalKaryawan.value = '${data['jumlah_karyawan'] ?? 0} orang';
        totalPakan.value = '${data['jumlah_pakan'] ?? 0} jenis';
        totalObat.value = '${data['jumlah_obat'] ?? 0} jenis';
        totalVaksin.value = '${data['jumlah_vaksin'] ?? 0} jenis';
        totalJadwal.value = '${data['jumlah_jadwal'] ?? 0} jadwal';

        if (data['notifikasi_hari_ini'] != null) {
          final List<Map<String, dynamic>> notificationsList = [];
          int unreadCount = 0;

          for (var item in data['notifikasi_hari_ini']) {
            notificationsList.add({
              'id': item['id'].toString(),
              'title': item['title'] ?? '',
              'body': item['body'] ?? '',
              'type': item['type'] ?? '',
              'is_read': item['is_read'] ?? false,
              'created_at': item['created_at'] ?? '',
              'icon': _getIconFromType(item['type'] ?? ''),
              'color': _getColorFromType(item['type'] ?? ''),
            });

            if (!(item['is_read'] ?? false)) {
              unreadCount++;
            }
          }

          notifications.assignAll(notificationsList);
          unreadNotifications.value = unreadCount;
        }
      } else {
        throw Exception('Format data tidak sesuai');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data dashboard: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      isLoadingDashboard.value = false;
    }
  }

  String _getIconFromType(String type) {
    switch (type.toLowerCase()) {
      case 'pakan':
      case 'food':
        return 'basket';
      case 'vaksin':
      case 'vaccine':
        return 'syringe';
      case 'obat':
      case 'medicine':
        return 'medicine';
      case 'jadwal':
      case 'schedule':
        return 'calendar';
      case 'warning':
        return 'warning';
      case 'info':
        return 'info';
      default:
        return 'notification';
    }
  }

  String _getColorFromType(String type) {
    switch (type.toLowerCase()) {
      case 'pakan':
      case 'food':
        return 'warning';
      case 'vaksin':
      case 'vaccine':
        return 'secondary';
      case 'obat':
      case 'medicine':
        return 'info';
      case 'jadwal':
      case 'schedule':
        return 'primary';
      case 'warning':
        return 'danger';
      case 'success':
        return 'success';
      default:
        return 'primary';
    }
  }

  Future<void> refreshDashboardData() async {
    await _fetchDashboardData();
  }

  void viewAllNotifications() {
    Get.toNamed(Routes.NOTIFIKASI);
  }

  void viewAllTasks() {}

  void selectKandang(String kandangId) {}

  Future<void> logout() async {
    try {
      isLoggingOut.value = true;

      await _storageService.clearStorage();

      Get.snackbar(
        'Logout Berhasil',
        'Anda telah keluar dari akun',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );

      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      print('Error saat logout: $e');

      Get.snackbar(
        'Gagal Logout',
        'Terjadi kesalahan saat logout',
        backgroundColor: AppColors.dangerLight,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoggingOut.value = false;
    }
  }

  void confirmLogout() {
    Get.dialog(
      AlertDialog(
        title: Text('Konfirmasi Logout'),
        content: Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
