import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';

class MasterDataController extends GetxController with GetTickerProviderStateMixin {
  final StorageService _storageService = Get.find<StorageService>();
  
  late TabController tabController;
  
  final currentTabIndex = 0.obs;
  final isLoading = false.obs;

  // Controllers untuk Pakan
  final pakanFormKey = GlobalKey<FormState>();
  final pakanJenisController = TextEditingController();
  final pakanNamaController = TextEditingController();
  final pakanSatuanController = TextEditingController();
  final pakanDeskripsiController = TextEditingController();

  // Controllers untuk Obat
  final obatFormKey = GlobalKey<FormState>();
  final obatJenisController = TextEditingController();
  final obatNamaController = TextEditingController();
  final obatSatuanController = TextEditingController();
  final obatDeskripsiController = TextEditingController();

  // Controllers untuk Vaksin
  final vaksinFormKey = GlobalKey<FormState>();
  final vaksinJenisController = TextEditingController();
  final vaksinNamaController = TextEditingController();
  final vaksinSatuanController = TextEditingController();
  final vaksinDeskripsiController = TextEditingController();

  // Dropdown options
  final satuanOptions = <String>[
    'kg',
    'gram',
    'botol',
    'vial',
    'sachet',
    'liter',
    'ml',
    'tablet',
    'kapsul'
  ].obs;

  final selectedPakanSatuan = RxnString();
  final selectedObatSatuan = RxnString();
  final selectedVaksinSatuan = RxnString();

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      currentTabIndex.value = tabController.index;
    });
  }

  @override
  void onClose() {
    tabController.dispose();
    
    // Dispose Pakan controllers
    pakanJenisController.dispose();
    pakanNamaController.dispose();
    pakanSatuanController.dispose();
    pakanDeskripsiController.dispose();
    
    // Dispose Obat controllers
    obatJenisController.dispose();
    obatNamaController.dispose();
    obatSatuanController.dispose();
    obatDeskripsiController.dispose();
    
    // Dispose Vaksin controllers
    vaksinJenisController.dispose();
    vaksinNamaController.dispose();
    vaksinSatuanController.dispose();
    vaksinDeskripsiController.dispose();
    
    super.onClose();
  }

  // API call untuk simpan pakan
  Future<void> savePakan() async {
    if (!pakanFormKey.currentState!.validate()) return;

    isLoading.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final requestData = {
        'jenis_pakan': pakanJenisController.text.trim(),
        'nama_pakan': pakanNamaController.text.trim(),
        'satuan': selectedPakanSatuan.value,
        'deskripsi_pakan': pakanDeskripsiController.text.trim(),
      };

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/admin/master-data/pakan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );

      final jsonResponse = json.decode(response.body);

      if (response.statusCode != 201 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Terjadi kesalahan saat menyimpan data pakan');
      }

      Get.snackbar(
        'Sukses',
        'Data pakan berhasil disimpan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );

      clearPakanForm();

    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menyimpan data pakan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // API call untuk simpan obat
  Future<void> saveObat() async {
    if (!obatFormKey.currentState!.validate()) return;

    isLoading.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final requestData = {
        'jenis_obat': obatJenisController.text.trim(),
        'nama_obat': obatNamaController.text.trim(),
        'satuan': selectedObatSatuan.value,
        'deskripsi_obat': obatDeskripsiController.text.trim(),
      };

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/admin/master-data/obat'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );

      final jsonResponse = json.decode(response.body);

      if (response.statusCode != 201 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Terjadi kesalahan saat menyimpan data obat');
      }

      Get.snackbar(
        'Sukses',
        'Data obat berhasil disimpan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );

      clearObatForm();

    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menyimpan data obat: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // API call untuk simpan vaksin
  Future<void> saveVaksin() async {
    if (!vaksinFormKey.currentState!.validate()) return;

    isLoading.value = true;
    
    try {
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final requestData = {
        'jenis_vaksin': vaksinJenisController.text.trim(),
        'nama_vaksin': vaksinNamaController.text.trim(),
        'satuan': selectedVaksinSatuan.value,
        'deskripsi_vaksin': vaksinDeskripsiController.text.trim(),
      };

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/admin/master-data/vaksin'),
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
        throw Exception(jsonResponse['message'] ?? 'Terjadi kesalahan saat menyimpan data vaksin');
      }

      Get.snackbar(
        'Sukses',
        'Data vaksin berhasil disimpan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );

      clearVaksinForm();

    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menyimpan data vaksin: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Clear form methods
  void clearPakanForm() {
    pakanJenisController.clear();
    pakanNamaController.clear();
    pakanSatuanController.clear();
    pakanDeskripsiController.clear();
    selectedPakanSatuan.value = null;
  }

  void clearObatForm() {
    obatJenisController.clear();
    obatNamaController.clear();
    obatSatuanController.clear();
    obatDeskripsiController.clear();
    selectedObatSatuan.value = null;
  }

  void clearVaksinForm() {
    vaksinJenisController.clear();
    vaksinNamaController.clear();
    vaksinSatuanController.clear();
    vaksinDeskripsiController.clear();
    selectedVaksinSatuan.value = null;
  }

  // Validation methods
  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  String? validateSatuan(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pilih satuan';
    }
    return null;
  }
}