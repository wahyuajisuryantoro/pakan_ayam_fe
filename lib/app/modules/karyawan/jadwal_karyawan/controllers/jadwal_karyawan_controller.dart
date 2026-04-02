import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class JadwalKaryawanController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  // Loading states
  final isLoading = false.obs;
  final isLoadingJadwal = false.obs;
  final isUpdatingStock = false.obs;

  // Data
  final jadwalHariIni = RxList<Map<String, dynamic>>([]);
  final selectedJadwal = Rx<Map<String, dynamic>?>(null);

  // Forms
  final catatanController = TextEditingController();
  final jumlahDigunakanController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchJadwalHariIni();
  }

  @override
  void onClose() {
    catatanController.dispose();
    jumlahDigunakanController.dispose();
    super.onClose();
  }

  String formatWaktuToIndonesian(String waktu) {
    if (waktu.isEmpty) return waktu;
    
    try {
      // Jika waktu dalam format "HH:mm" atau "HH:mm:ss"
      if (waktu.contains(':')) {
        final parts = waktu.split(':');
        if (parts.length >= 2) {
          final hour = int.parse(parts[0]);
          final minute = parts[1];
          return '${hour.toString().padLeft(2, '0')}.${minute} WIB';
        }
      }
      
      // Jika waktu dalam format lain, coba parse sebagai DateTime
      final dateTime = DateTime.tryParse(waktu);
      if (dateTime != null) {
        return '${dateTime.hour.toString().padLeft(2, '0')}.${dateTime.minute.toString().padLeft(2, '0')} WIB';
      }
      
      return waktu; // Return original jika tidak bisa diparse
    } catch (e) {
      return waktu; // Return original jika error
    }
  }

  // Fetch jadwal hari ini untuk karyawan
  Future<void> fetchJadwalHariIni() async {
    isLoadingJadwal.value = true;

    try {
      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/karyawan/jadwal-hari-ini'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      print(response.body);
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] != null) {
          jadwalHariIni
              .assignAll(List<Map<String, dynamic>>.from(jsonData['data']));
        } else {
          jadwalHariIni.clear();
        }
      } else {
        throw Exception('Gagal memuat jadwal: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat jadwal hari ini: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
      jadwalHariIni.clear();
    } finally {
      isLoadingJadwal.value = false;
    }
  }

  // Update stock berdasarkan jadwal
  Future<void> updateStockFromJadwal({
    required int jadwalReferenceId,
    required String jenisItem,
    required int itemId,
    required int jumlahDigunakan,
    required String catatan,
  }) async {
    if (catatan.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Catatan harus diisi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
      return;
    }

    if (jumlahDigunakan <= 0) {
      Get.snackbar(
        'Error',
        'Jumlah yang digunakan harus lebih dari 0',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
      return;
    }

    isUpdatingStock.value = true;

    try {
      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final requestData = {
        'jadwal_reference_id': jadwalReferenceId,
        'jenis_item': jenisItem,
        'item_id': itemId,
        'jumlah_digunakan': jumlahDigunakan,
        'catatan': catatan,
      };

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/karyawan/update-stok-from-jadwal'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );
      print(response.body);
      final jsonResponse = json.decode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        Get.snackbar(
          'Sukses',
          jsonResponse['message'] ?? 'Stock berhasil diperbarui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: Colors.white,
        );

        catatanController.clear();
        jumlahDigunakanController.clear();

        await fetchJadwalHariIni();

        Get.back();
      } else {
        throw Exception(jsonResponse['message'] ?? 'Gagal memperbarui stock');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memperbarui stock: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      isUpdatingStock.value = false;
    }
  }

  // Show update stock dialog
  void showUpdateStockDialog(Map<String, dynamic> item) {
    catatanController.clear();
    jumlahDigunakanController.text = item['jumlah_digunakan'].toString();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  _getItemIcon(item['type']),
                  color: _getItemColor(item['type']),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update Stock ${item['type'].toString().toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item['nama'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Jadwal:',
                          style: TextStyle(color: Colors.grey[600])),
                      Text('${item['jumlah_digunakan']} ${item['satuan']}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Stock Saat Ini:',
                          style: TextStyle(color: Colors.grey[600])),
                      Text('${item['stok_saat_ini']} ${item['satuan']}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Waktu:', style: TextStyle(color: Colors.grey[600])),
                      Text(item['waktu'] ?? ''),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: jumlahDigunakanController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah Digunakan (${item['satuan']})',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.edit),
              ),
            ),

            const SizedBox(height: 16),

            // Catatan
            TextField(
              controller: catatanController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Catatan Pelaksanaan',
                hintText: 'Tuliskan catatan tentang pelaksanaan tugas ini...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.note_add),
              ),
            ),

            const SizedBox(height: 20),

            // Submit button
            Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isUpdatingStock.value
                        ? null
                        : () {
                            final jumlah =
                                int.tryParse(jumlahDigunakanController.text) ??
                                    0;
                            updateStockFromJadwal(
                              jadwalReferenceId: item['reference_id'],
                              jenisItem: item['type'],
                              itemId: item['id'],
                              jumlahDigunakan: jumlah,
                              catatan: catatanController.text.trim(),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isUpdatingStock.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Update Stock',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                )),

            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Helper methods
  IconData _getItemIcon(String type) {
    switch (type) {
      case 'pakan':
        return Icons.restaurant;
      case 'obat':
        return Icons.medical_services;
      case 'vaksin':
        return Icons.vaccines;
      default:
        return Icons.inventory;
    }
  }

  Color _getItemColor(String type) {
    switch (type) {
      case 'pakan':
        return const Color(0xFFFF9800);
      case 'obat':
        return const Color(0xFF2196F3);
      case 'vaksin':
        return const Color(0xFF9C27B0);
      default:
        return AppColors.primary;
    }
  }

  String get formattedToday {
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
    return '${daysIndo[dayOfWeek - 1]}, ${now.day} ${monthsIndo[now.month - 1]} ${now.year}';
  }
}
