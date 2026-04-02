import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';

class NotifikasiKaryawanController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  
  final isLoading = false.obs;
  final isLoadingAction = false.obs;
  final notifications = RxList<Map<String, dynamic>>([]);
  final unreadCount = 0.obs;
  
  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  // Get all notifications
  Future<void> fetchNotifications() async {
    isLoading.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat notifikasi: ${response.statusCode}');
      }
      
      final jsonData = json.decode(response.body);
      
      if (jsonData['success'] == true && jsonData['data'] != null) {
        final List<Map<String, dynamic>> notificationList = [];
        
        for (var item in jsonData['data']) {
          notificationList.add({
            'id': item['id'],
            'user_id': item['user_id'],
            'title': item['title'] ?? '',
            'body': item['body'] ?? '',
            'type': item['type'] ?? '',
            'data_id': item['data_id'],
            'is_read': item['is_read'] ?? false,
            'is_sent': item['is_sent'] ?? false,
            'sent_at': item['sent_at'],
            'created_at': item['created_at'],
            'updated_at': item['updated_at'],
          });
        }
        
        notifications.assignAll(notificationList);
        _updateUnreadCount();
      } else {
        throw Exception('Format data tidak sesuai');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat notifikasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    isLoadingAction.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.put(
        Uri.parse('${BaseUrl.baseUrl}/notifications/read-all'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      final jsonResponse = json.decode(response.body);
      
      if (response.statusCode != 200 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Gagal menandai semua notifikasi sebagai dibaca');
      }
      
      // Update local state
      for (var notification in notifications) {
        notification['is_read'] = true;
      }
      notifications.refresh();
      _updateUnreadCount();
      
      Get.snackbar(
        'Sukses',
        'Semua notifikasi telah ditandai sebagai dibaca',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menandai notifikasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingAction.value = false;
    }
  }

  // Mark specific notification as read
  Future<void> markAsRead(int notificationId) async {
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.put(
        Uri.parse('${BaseUrl.baseUrl}/notifications/$notificationId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      final jsonResponse = json.decode(response.body);
      
      if (response.statusCode != 200 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Gagal menandai notifikasi sebagai dibaca');
      }
      
      // Update local state
      final index = notifications.indexWhere((notification) => notification['id'] == notificationId);
      if (index != -1) {
        notifications[index]['is_read'] = true;
        notifications.refresh();
        _updateUnreadCount();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menandai notifikasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Delete specific notification
  Future<void> deleteNotification(int notificationId) async {
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.delete(
        Uri.parse('${BaseUrl.baseUrl}/notifications/$notificationId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      final jsonResponse = json.decode(response.body);
      
      if (response.statusCode != 200 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Gagal menghapus notifikasi');
      }
      
      // Remove from local state
      notifications.removeWhere((notification) => notification['id'] == notificationId);
      _updateUnreadCount();
      
      Get.snackbar(
        'Sukses',
        'Notifikasi berhasil dihapus',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus notifikasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Delete all notifications
  Future<void> deleteAllNotifications() async {
    isLoadingAction.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.delete(
        Uri.parse('${BaseUrl.baseUrl}/notifications/all'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      final jsonResponse = json.decode(response.body);
      
      if (response.statusCode != 200 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Gagal menghapus semua notifikasi');
      }
      
      // Clear local state
      notifications.clear();
      _updateUnreadCount();
      
      Get.snackbar(
        'Sukses',
        'Semua notifikasi berhasil dihapus',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus notifikasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingAction.value = false;
    }
  }

  // Refresh notifications
  Future<void> refreshNotifications() async {
    await fetchNotifications();
  }

  // Update unread count
  void _updateUnreadCount() {
    unreadCount.value = notifications.where((notification) => notification['is_read'] == false).length;
  }

  // Get notification icon based on type
  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'pakan':
        return Icons.restaurant;
      case 'vaksin':
        return Icons.medical_services;
      case 'obat':
        return Icons.medication;
      case 'pemeliharaan_ayam':
        return Icons.home;
      case 'penugasan':
        return Icons.assignment;
      default:
        return Icons.notifications;
    }
  }

  // Get notification type display text
  String getNotificationTypeText(String type) {
    switch (type) {
      case 'pakan':
        return 'Pemberian Pakan';
      case 'vaksin':
        return 'Vaksinasi';
      case 'obat':
        return 'Pemberian Obat';
      case 'pemeliharaan_ayam':
        return 'Pemeliharaan Ayam';
      case 'penugasan':
        return 'Penugasan';
      default:
        return 'Notifikasi';
    }
  }

  // Format date time
  String formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return '';
    
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      
      if (difference.inDays > 0) {
        return '${difference.inDays} hari yang lalu';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} jam yang lalu';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} menit yang lalu';
      } else {
        return 'Baru saja';
      }
    } catch (e) {
      return '';
    }
  }

  // Show delete confirmation dialog
  void showDeleteConfirmation(int notificationId, String title) {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Notifikasi'),
        content: Text('Apakah Anda yakin ingin menghapus notifikasi "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              deleteNotification(notificationId);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Show delete all confirmation dialog
  void showDeleteAllConfirmation() {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Semua Notifikasi'),
        content: const Text('Apakah Anda yakin ingin menghapus semua notifikasi?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              deleteAllNotifications();
            },
            child: const Text('Hapus Semua', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}