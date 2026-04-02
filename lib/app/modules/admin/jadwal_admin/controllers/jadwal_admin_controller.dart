import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/service/fcm_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class JadwalAdminController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final FCMService _fcmService = Get.find<FCMService>();

  final formKey = GlobalKey<FormState>();
  final searchEmployeeController = TextEditingController();

  final isLoading = false.obs;
  final isLoadingPeriodes = false.obs;
  final isLoadingKaryawan = false.obs;
  final isLoadingMasterData = false.obs;

  // Selected values
  final selectedPeriode = Rx<Map<String, dynamic>?>(null);
  final selectedDate = Rx<DateTime?>(null);
  final selectedEmployees = RxList<String>([]);

  // Data lists
  final periodes = RxList<Map<String, dynamic>>([]);
  final allEmployees = RxList<Map<String, dynamic>>([]);
  final filteredEmployees = RxList<Map<String, dynamic>>([]);
  final pakanList = RxList<Map<String, dynamic>>([]);
  final obatList = RxList<Map<String, dynamic>>([]);
  final vaksinList = RxList<Map<String, dynamic>>([]);

  final deviceInfo = RxMap<String, String>({});

  // Jadwal activities
  final jadwalPakan = RxList<Map<String, dynamic>>([]);
  final jadwalObat = RxList<Map<String, dynamic>>([]);
  final jadwalVaksin = RxList<Map<String, dynamic>>([]);

  // Getters
  String get formattedSelectedDate {
    if (selectedDate.value == null) return 'Pilih Tanggal';
    final formatter = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
    return formatter.format(selectedDate.value!);
  }

  String get selectedEmployeeCount {
    final count = selectedEmployees.length;
    return count > 0 ? '$count karyawan dipilih' : 'Pilih karyawan';
  }

  String formatDateToIndonesian(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';

    try {
      final DateTime date = DateTime.parse(dateString);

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

      final int dayOfWeek = date.weekday;
      return '${daysIndo[dayOfWeek - 1]}, ${date.day} ${monthsIndo[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

 void updatePeriodeDisplayText() {
  for (var periode in periodes) {
    if (periode['tgl_mulai'] != null && periode['tgl_selesai'] != null) {
      final startDate = formatDateToIndonesian(periode['tgl_mulai']);
      final endDate = formatDateToIndonesian(periode['tgl_selesai']);
      periode['display_text'] = '$startDate - $endDate';
    }
  }
}

  @override
  void onInit() {
    super.onInit();
    searchEmployeeController.addListener(_filterEmployees);
    _loadInitialData();
    getDeviceInfo();
  }

  @override
  void onClose() {
    searchEmployeeController.dispose();
    super.onClose();
  }

  Future<void> getDeviceInfo() async {
    try {
      final info = await _fcmService.getDeviceInfo();
      deviceInfo.value = info;
    } catch (e) {
      deviceInfo.value = {'type': 'unknown', 'name': 'Unknown Device'};
    }
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      fetchPeriodes(),
      fetchKaryawan(),
      fetchMasterData(),
    ]);
  }

  // Fetch periodes from API
 Future<void> fetchPeriodes() async {
  isLoadingPeriodes.value = true;
  
  try {
    String? token = _storageService.getToken();
    
    if (token == null) {
      throw Exception('Token tidak ditemukan');
    }

    final response = await http.get(
      Uri.parse('${BaseUrl.baseUrl}/admin/periode'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      
      if (jsonData['success'] == true && jsonData['data'] != null) {
        periodes.assignAll(List<Map<String, dynamic>>.from(jsonData['data']));
        updatePeriodeDisplayText(); // Tambahkan baris ini
      } else {
        throw Exception('Format data tidak sesuai');
      }
    } else {
      throw Exception('Gagal mengambil data periode: ${response.statusCode}');
    }
  } catch (e) {
    Get.snackbar(
      'Error',
      'Gagal memuat data periode: ${e.toString()}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.danger,
      colorText: Colors.white,
    );
  } finally {
    isLoadingPeriodes.value = false;
  }
}

  // Fetch karyawan - reuse same endpoint as penugasan
  Future<void> fetchKaryawan() async {
    isLoadingKaryawan.value = true;

    try {
      String? token = _storageService.getToken();
      final response = await http.get(
        Uri.parse('${BaseUrl.baseUrl}/penugasan/get-karyawan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal memuat data karyawan: ${response.statusCode}');
      }

      final jsonData = json.decode(response.body);

      if (jsonData['success'] == true && jsonData['data'] != null) {
        final List<Map<String, dynamic>> karyawanList = [];

        if (jsonData['data'] is List) {
          for (var item in jsonData['data']) {
            karyawanList.add({
              'id': item['id'].toString(),
              'name': item['name'] ?? '',
              'email': item['email'] ?? '',
              'alamat': item['alamat'] ?? '',
              'kontak': item['kontak']?.toString() ?? '',
            });
          }
        } else if (jsonData['data']['data'] is List) {
          for (var item in jsonData['data']['data']) {
            karyawanList.add({
              'id': item['id'].toString(),
              'name': item['name'] ?? '',
              'email': item['email'] ?? '',
              'alamat': item['alamat'] ?? '',
              'kontak': item['kontak']?.toString() ?? '',
            });
          }
        }

        allEmployees.assignAll(karyawanList);
        filteredEmployees.assignAll(karyawanList);
      } else {
        throw Exception('Format data tidak sesuai');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data karyawan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      filteredEmployees.assignAll(allEmployees);
    } finally {
      isLoadingKaryawan.value = false;
    }
  }

  // Fetch master data
  Future<void> fetchMasterData() async {
    isLoadingMasterData.value = true;

    try {
      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final responses = await Future.wait([
        http.get(Uri.parse('${BaseUrl.baseUrl}/admin/master-data/pakan'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json'
            }),
        http.get(Uri.parse('${BaseUrl.baseUrl}/admin/master-data/obat'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json'
            }),
        http.get(Uri.parse('${BaseUrl.baseUrl}/admin/master-data/vaksin'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json'
            }),
      ]);

      // Process pakan
      if (responses[0].statusCode == 200) {
        final pakanData = json.decode(responses[0].body);
        if (pakanData['success'] == true) {
          pakanList
              .assignAll(List<Map<String, dynamic>>.from(pakanData['data']));
        }
      }

      // Process obat
      if (responses[1].statusCode == 200) {
        final obatData = json.decode(responses[1].body);
        if (obatData['success'] == true) {
          obatList.assignAll(List<Map<String, dynamic>>.from(obatData['data']));
        }
      }

      // Process vaksin
      if (responses[2].statusCode == 200) {
        final vaksinData = json.decode(responses[2].body);
        if (vaksinData['success'] == true) {
          vaksinList
              .assignAll(List<Map<String, dynamic>>.from(vaksinData['data']));
        }
      }
    } catch (e) {
      print('Error fetching master data: $e');
    } finally {
      isLoadingMasterData.value = false;
    }
  }

  void _filterEmployees() {
    final query = searchEmployeeController.text.toLowerCase();
    if (query.isEmpty) {
      filteredEmployees.assignAll(allEmployees);
    } else {
      filteredEmployees.assignAll(allEmployees
          .where((employee) =>
              employee['name'].toString().toLowerCase().contains(query) ||
              employee['email'].toString().toLowerCase().contains(query) ||
              (employee['alamat'] != null &&
                  employee['alamat'].toString().toLowerCase().contains(query)))
          .toList());
    }
  }

  void toggleEmployeeSelection(String employeeId) {
    if (selectedEmployees.contains(employeeId)) {
      selectedEmployees.remove(employeeId);
    } else {
      selectedEmployees.add(employeeId);
    }
  }

  void selectAllEmployees() {
    if (selectedEmployees.length == allEmployees.length) {
      selectedEmployees.clear();
    } else {
      selectedEmployees
          .assignAll(allEmployees.map((e) => e['id'].toString()).toList());
    }
  }

  // Add jadwal activities
  void addJadwalPakan() {
    jadwalPakan.add({
      'pakan_id': null,
      'jumlah_pakan': 1,
      'waktu': '08:00',
    });
  }

  void addJadwalObat() {
    jadwalObat.add({
      'obat_id': null,
      'jumlah_obat': 1,
      'waktu': '14:00',
    });
  }

  void addJadwalVaksin() {
    jadwalVaksin.add({
      'vaksin_id': null,
      'jumlah_vaksin': 1,
      'waktu': '09:00',
    });
  }

  // Remove jadwal activities
  void removeJadwalPakan(int index) {
    jadwalPakan.removeAt(index);
  }

  void removeJadwalObat(int index) {
    jadwalObat.removeAt(index);
  }

  void removeJadwalVaksin(int index) {
    jadwalVaksin.removeAt(index);
  }

  // Pick date
  Future<void> pickDate(BuildContext context) async {
    final initialDate =
        selectedDate.value ?? DateTime.now().add(const Duration(days: 1));
    final firstDate = DateTime.now();
    final lastDate = DateTime.now().add(const Duration(days: 365));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      selectedDate.value = pickedDate;
    }
  }

  // Submit jadwal
  Future<void> submitJadwal() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedPeriode.value == null) {
      Get.snackbar('Error', 'Pilih periode terlebih dahulu');
      return;
    }

    if (selectedDate.value == null) {
      Get.snackbar('Error', 'Pilih tanggal penjadwalan');
      return;
    }

    if (selectedEmployees.isEmpty) {
      Get.snackbar('Error', 'Pilih minimal satu karyawan');
      return;
    }

    if (jadwalPakan.isEmpty && jadwalObat.isEmpty && jadwalVaksin.isEmpty) {
      Get.snackbar('Error', 'Tambahkan minimal satu aktivitas jadwal');
      return;
    }

    isLoading.value = true;

    try {
      String formattedDate =
          DateFormat('yyyy-MM-dd').format(selectedDate.value!);
      String? fcmToken = _storageService.getFcmToken();

      // Prepare request data
      final requestData = {
        'periode_id': selectedPeriode.value!['id'],
        'tgl_penjadwalan': formattedDate,
        'karyawan_ids': selectedEmployees.map((id) => int.parse(id)).toList(),
        'jadwal_pakan':
            jadwalPakan.where((item) => item['pakan_id'] != null).toList(),
        'jadwal_obat':
            jadwalObat.where((item) => item['obat_id'] != null).toList(),
        'jadwal_vaksin':
            jadwalVaksin.where((item) => item['vaksin_id'] != null).toList(),
        'admin_device_token': fcmToken ?? '',
        'device_type': deviceInfo['type'] ?? 'unknown',
        'device_name': deviceInfo['name'] ?? 'Unknown Device',
      };

      String? token = _storageService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/admin/jadwal'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );
      print(response.body);
      final jsonResponse = json.decode(response.body);

      if (response.statusCode != 201 || jsonResponse['success'] != true) {
        throw Exception(
            jsonResponse['message'] ?? 'Terjadi kesalahan saat membuat jadwal');
      }

      // Clear form
      clearForm();

      Get.snackbar(
        'Sukses',
        'Jadwal berhasil dibuat dan notifikasi dikirim ke karyawan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.back();
    } catch (e) {
      print(e);
      Get.snackbar(
        'Error',
        'Gagal membuat jadwal: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Clear form
  void clearForm() {
    selectedPeriode.value = null;
    selectedDate.value = null;
    selectedEmployees.clear();
    jadwalPakan.clear();
    jadwalObat.clear();
    jadwalVaksin.clear();
    searchEmployeeController.clear();
  }
}
