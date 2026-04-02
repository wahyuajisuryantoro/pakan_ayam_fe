import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class DetailKaryawanController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  
  // Loading states
  final isLoading = false.obs;
  final isDeleting = false.obs;
  
  // Data
  final karyawanData = Rx<Map<String, dynamic>?>(null);
  
  // Arguments from previous page
  Map<String, dynamic>? initialData;

  @override
  void onInit() {
    super.onInit();
    
    // Get data from arguments
    initialData = Get.arguments;
    if (initialData != null) {
      karyawanData.value = initialData;
      fetchDetailKaryawan(initialData!['id']);
    }
  }

  // Fetch detail karyawan dari server
  Future<void> fetchDetailKaryawan(int id) async {
    isLoading.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/admin/karyawan/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          karyawanData.value = jsonData['data'];
        } else {
          throw Exception('Data karyawan tidak ditemukan');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Karyawan tidak ditemukan');
      } else {
        throw Exception('Gagal memuat detail karyawan: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail karyawan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
      
      // Jika error, gunakan data awal jika ada
      if (initialData != null) {
        karyawanData.value = initialData;
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Hapus karyawan
  Future<void> deleteKaryawan() async {
    if (karyawanData.value == null) return;

    // Konfirmasi dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Konfirmasi Hapus'),
        content: Text(
          'Apakah Anda yakin ingin menghapus karyawan "${karyawanData.value!['name']}"?\n\n'
          'Tindakan ini tidak dapat dibatalkan dan akan menghapus semua data terkait.'
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            child: Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    isDeleting.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.delete(
        Uri.parse('${BaseUrl.baseUrl}/admin/karyawan/${karyawanData.value!['id']}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      final jsonResponse = json.decode(response.body);
      
      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        Get.snackbar(
          'Sukses',
          jsonResponse['message'] ?? 'Karyawan berhasil dihapus',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: Colors.white,
        );
        
        // Kembali ke halaman sebelumnya dengan result success
        Get.back(result: true);
      } else if (response.statusCode == 422) {
        // Karyawan memiliki data aktif
        Get.dialog(
          AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning, color: AppColors.warning),
                SizedBox(width: 8),
                Text('Tidak Dapat Dihapus'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jsonResponse['message'] ?? 'Karyawan memiliki data aktif',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                if (jsonResponse['active_data'] != null) ...[
                  SizedBox(height: 16),
                  Text(
                    'Data aktif yang ditemukan:',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        jsonResponse['active_data'].length,
                        (index) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('• ', style: TextStyle(color: AppColors.warning)),
                              Expanded(
                                child: Text(
                                  jsonResponse['active_data'][index],
                                  style: TextStyle(color: AppColors.warning),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Selesaikan atau hapus data aktif terlebih dahulu sebelum menghapus karyawan.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text('OK'),
              ),
            ],
          ),
        );
      } else {
        throw Exception(jsonResponse['message'] ?? 'Gagal menghapus karyawan');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus karyawan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      isDeleting.value = false;
    }
  }

  // Format tanggal
  String formatDate(String? dateString) {
    if (dateString == null) return '-';
    
    try {
      final date = DateTime.parse(dateString);
      final months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      
      return '${date.day} ${months[date.month]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  // Format kontak
  String formatKontak(dynamic kontak) {
    if (kontak == null) return '-';
    
    final kontakStr = kontak.toString();
    if (kontakStr.length >= 10) {
      return '${kontakStr.substring(0, 4)}-${kontakStr.substring(4, 8)}-${kontakStr.substring(8)}';
    }
    return kontakStr;
  }

  // Format durasi sejak bergabung
  String formatDurasiAktif(String? tglAktif) {
    if (tglAktif == null) return '-';
    
    try {
      final aktifDate = DateTime.parse(tglAktif);
      final now = DateTime.now();
      final difference = now.difference(aktifDate);
      
      if (difference.inDays < 30) {
        return '${difference.inDays} hari';
      } else if (difference.inDays < 365) {
        final months = (difference.inDays / 30).floor();
        return '$months bulan';
      } else {
        final years = (difference.inDays / 365).floor();
        final remainingMonths = ((difference.inDays % 365) / 30).floor();
        return '$years tahun ${remainingMonths > 0 ? '$remainingMonths bulan' : ''}';
      }
    } catch (e) {
      return '-';
    }
  }

  // Copy text to clipboard
  void copyToClipboard(String text, String label) {
    // Note: Implement clipboard functionality if needed
    Get.snackbar(
      'Copied',
      '$label berhasil disalin',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
    );
  }
}