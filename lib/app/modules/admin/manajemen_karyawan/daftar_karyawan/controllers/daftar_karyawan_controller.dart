import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/routes/app_pages.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class DaftarKaryawanController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  
  // Loading states
  final isLoading = false.obs;
  final isDeleting = false.obs;
  
  // Data
  final karyawanList = RxList<Map<String, dynamic>>([]);
  final filteredKaryawanList = RxList<Map<String, dynamic>>([]);
  
  // Search
  final searchController = TextEditingController();
  final isSearching = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchKaryawan();
    searchController.addListener(_filterKaryawan);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // Fetch semua karyawan
  Future<void> fetchKaryawan() async {
    isLoading.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      
      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/admin/karyawan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          karyawanList.assignAll(List<Map<String, dynamic>>.from(jsonData['data']));
          filteredKaryawanList.assignAll(karyawanList);
        } else {
          karyawanList.clear();
          filteredKaryawanList.clear();
        }
      } else {
        throw Exception('Gagal memuat data karyawan: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data karyawan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
      karyawanList.clear();
      filteredKaryawanList.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // Filter karyawan berdasarkan pencarian
  void _filterKaryawan() {
    final query = searchController.text.toLowerCase();
    if (query.isEmpty) {
      filteredKaryawanList.assignAll(karyawanList);
    } else {
      filteredKaryawanList.assignAll(
        karyawanList.where((karyawan) =>
          karyawan['name'].toString().toLowerCase().contains(query) ||
          (karyawan['alamat'] != null && 
           karyawan['alamat'].toString().toLowerCase().contains(query)) ||
          (karyawan['kontak'] != null && 
           karyawan['kontak'].toString().contains(query))
        ).toList()
      );
    }
  }

  // Hapus karyawan
  Future<void> deleteKaryawan(Map<String, dynamic> karyawan) async {
    // Konfirmasi dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Konfirmasi Hapus'),
        content: Text(
          'Apakah Anda yakin ingin menghapus karyawan "${karyawan['name']}"?\n\n'
          'Tindakan ini tidak dapat dibatalkan.'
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
        Uri.parse('${BaseUrl.baseUrl}/admin/karyawan/${karyawan['id']}'),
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
        
        // Refresh data
        await fetchKaryawan();
      } else if (response.statusCode == 422) {
        // Karyawan memiliki data aktif
        Get.dialog(
          AlertDialog(
            title: Text('Tidak Dapat Dihapus'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(jsonResponse['message'] ?? 'Karyawan memiliki data aktif'),
                if (jsonResponse['active_data'] != null) ...[
                  SizedBox(height: 12),
                  Text('Data aktif:'),
                  ...List.generate(
                    jsonResponse['active_data'].length,
                    (index) => Padding(
                      padding: EdgeInsets.only(left: 16, top: 4),
                      child: Text('• ${jsonResponse['active_data'][index]}'),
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

  // Navigate to detail
  void goToDetail(Map<String, dynamic> karyawan) {
    Get.toNamed(Routes.DETAIL_KARYAWAN, arguments: karyawan);
  }

  // Navigate to add karyawan
  void goToAddKaryawan() {
    Get.toNamed(Routes.TAMBAH_KARYAWAN)?.then((result) {
      if (result == true) {
        fetchKaryawan(); // Refresh jika berhasil tambah
      }
    });
  }

  // Format tanggal
  String formatDate(String? dateString) {
    if (dateString == null) return '-';
    
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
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
}