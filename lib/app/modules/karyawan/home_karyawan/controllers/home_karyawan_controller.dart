import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/routes/app_pages.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class HomeKaryawanController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  final isLoggingOut = RxBool(false);
  final isLoading = RxBool(false);
  final isLoadingDashboard = RxBool(false);

  final userName = RxString('');
  final userEmail = RxString('');
  final userRole = RxString('');
  final isAdmin = RxBool(false);
  final currentDate = RxString('');

  final myTasks = RxList<Map<String, dynamic>>([]);
  final tugasHariIni = RxList<Map<String, dynamic>>([]);
  final recentTasks = RxList<Map<String, dynamic>>([]);

  final taskSummary = RxMap<String, int>({
    'pending': 0,
    'in_progress': 0,
    'completed': 0,
    'cancelled': 0,
  });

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
      userRole.value = isAdmin.value ? 'Admin' : 'Karyawan';
    } else {
      userName.value = 'no data';
      userEmail.value = 'no data';
      isAdmin.value = false;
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
        Uri.parse('${BaseUrl.baseUrl}/home-karyawan/dashboard-summary'),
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

        if (data['user'] != null) {
          userName.value = data['user']['name'] ?? '';
          userEmail.value = data['user']['email'] ?? '';
          userRole.value = data['user']['role'] ?? '';
        }

        if (data['status_penugasan'] != null) {
          taskSummary['pending'] = data['status_penugasan']['pending'] ?? 0;
          taskSummary['in_progress'] =
              data['status_penugasan']['in_progress'] ?? 0;
          taskSummary['completed'] = data['status_penugasan']['completed'] ?? 0;
          taskSummary['cancelled'] = data['status_penugasan']['cancelled'] ?? 0;
        }

        unreadNotifications.value = data['unread_notifications'] ?? 0;

        await _fetchTugasHariIni();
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

  Future<void> _fetchTugasHariIni() async {
    try {
      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/home-karyawan/tugas-hari-ini'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<Map<String, dynamic>> tugasList = [];

          for (var item in jsonData['data']['tugas_hari_ini']) {
            tugasList.add({
              'id': item['id'].toString(),
              'title': item['judul'] ?? '',
              'description': item['deskripsi'] ?? '',
              'date': item['tanggal'] ?? '',
              'time': item['waktu'] ?? '',
              'type': item['jenis_penugasan'] ?? '',
              'status': item['status'] ?? '',
              'icon': _getIconFromType(item['jenis_penugasan'] ?? ''),
              'color': _getColorFromType(item['jenis_penugasan'] ?? ''),
            });
          }

          tugasHariIni.assignAll(tugasList);
        }
      }
    } catch (e) {
      print('Error fetching tugas hari ini: $e');
    }
  }

  Future<void> _fetchRecentTasks() async {
    try {
      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/home-karyawan/recent-tasks'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<Map<String, dynamic>> tasksList = [];

          for (var item in jsonData['data']['recent_tasks']) {
            tasksList.add({
              'id': item['id'].toString(),
              'title': item['judul'] ?? '',
              'description': item['deskripsi'] ?? '',
              'date': item['tanggal'] ?? '',
              'time': item['waktu'] ?? '',
              'type': item['jenis_penugasan'] ?? '',
              'status': item['status'] ?? '',
              'icon': _getIconFromType(item['jenis_penugasan'] ?? ''),
              'color': _getColorFromType(item['jenis_penugasan'] ?? ''),
            });
          }

          recentTasks.assignAll(tasksList);
        }
      }
    } catch (e) {
      print('Error fetching recent tasks: $e');
    }
  }

  String _getIconFromType(String type) {
    switch (type) {
      case 'pakan':
        return 'basket';
      case 'vaksin':
        return 'syringe';
      case 'obat':
        return 'medicine';
      case 'pemeliharaan_ayam':
        return 'home';
      default:
        return 'task';
    }
  }

  String _getColorFromType(String type) {
    switch (type) {
      case 'pakan':
        return 'warning';
      case 'vaksin':
        return 'secondary';
      case 'obat':
        return 'info';
      case 'pemeliharaan_ayam':
        return 'success';
      default:
        return 'primary';
    }
  }

  Future<void> refreshData() async {
    await _fetchDashboardData();
  }

  void viewAllNotifications() {
    Get.toNamed(Routes.NOTIFIKASI_KARYAWAN);
  }

  void viewAllTasks() {}

  void viewTaskDetail(String taskId) {}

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
