import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pakan_ayam/app/constant/base_url.dart';
import 'package:pakan_ayam/app/service/storage_service.dart';
import 'package:pakan_ayam/app/service/fcm_service.dart';

class PenugasanFormController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final FCMService _fcmService = Get.find<FCMService>();
  
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  final searchEmployeeController = TextEditingController();
  
  final formKey = GlobalKey<FormState>();
  
  final selectedTaskType = Rx<String?>(null);
  final dueDate = Rx<DateTime?>(null);
  final dueTime = Rx<TimeOfDay?>(TimeOfDay(hour: 8, minute: 0));
  final isLoading = false.obs;
  final isLoadingKaryawan = false.obs;
  
  final selectedEmployees = RxList<String>([]);
  final filteredEmployees = RxList<Map<String, dynamic>>([]);
  final allEmployees = RxList<Map<String, dynamic>>([]);
  
  final deviceInfo = RxMap<String, String>({});
  
  final taskTypes = [
    {'id': 'pakan', 'title': 'Pemberian Pakan', 'icon': 'shopping_basket_2_line'},
    {'id': 'vaksin', 'title': 'Vaksinasi', 'icon': 'syringe_line'},
    {'id': 'obat', 'title': 'Pemberian Obat', 'icon': 'medicine_bottle_line'},
    {'id': 'pemeliharaan_ayam', 'title': 'Pemeliharaan Ayam', 'icon': 'home_4_line'},
  ];

  String get formattedDueDate {
    if (dueDate.value == null) return 'Pilih Tanggal';
    
    final formatter = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
    return formatter.format(dueDate.value!);
  }

  String get formattedDueTime {
    if (dueTime.value == null) return 'Pilih Waktu';
    
    return '${dueTime.value!.hour.toString().padLeft(2, '0')}:${dueTime.value!.minute.toString().padLeft(2, '0')}';
  }

  String get selectedEmployeeCount {
    final count = selectedEmployees.length;
    return count > 0 ? '$count karyawan dipilih' : 'Pilih karyawan';
  }
  
  @override
  void onInit() {
    super.onInit();
    searchEmployeeController.addListener(_filterEmployees);
    fetchKaryawan();
    getDeviceInfo();
  }
  
  @override
  void onClose() {
    titleController.dispose();
    messageController.dispose();
    searchEmployeeController.dispose();
    super.onClose();
  }
  
  Future<void> getDeviceInfo() async {
    try {
      final info = await _fcmService.getDeviceInfo();
      deviceInfo.value = info;
    } catch (e) {
      deviceInfo.value = {
        'type': 'unknown',
        'name': 'Unknown Device'
      };
    }
  }
  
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

  void _filterEmployees() {
    final query = searchEmployeeController.text.toLowerCase();
    if (query.isEmpty) {
      filteredEmployees.assignAll(allEmployees);
    } else {
      filteredEmployees.assignAll(
        allEmployees.where((employee) => 
          employee['name'].toString().toLowerCase().contains(query) ||
          employee['email'].toString().toLowerCase().contains(query) ||
          (employee['alamat'] != null && employee['alamat'].toString().toLowerCase().contains(query))
        ).toList()
      );
    }
  }

  void toggleEmployeeSelection(String employeeId) {
    if (selectedEmployees.contains(employeeId)) {
      selectedEmployees.remove(employeeId);
    } else {
      selectedEmployees.add(employeeId);
    }
  }

  void selectTaskType(String taskId) {
    selectedTaskType.value = taskId;
  }

  void selectAllEmployees() {
    if (selectedEmployees.length == allEmployees.length) {
      selectedEmployees.clear();
    } else {
      selectedEmployees.assignAll(allEmployees.map((e) => e['id'].toString()).toList());
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final initialDate = dueDate.value ?? DateTime.now().add(const Duration(days: 1));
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
              primary: Color(0xFF3F51B5),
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
      dueDate.value = pickedDate;
    }
  }
  
  Future<void> pickTime(BuildContext context) async {
    final initialTime = dueTime.value ?? TimeOfDay(hour: 8, minute: 0);
    
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3F51B5),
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
    
    if (pickedTime != null) {
      dueTime.value = pickedTime;
    }
  }
  
  Future<void> submitForm() async {
    if (!formKey.currentState!.validate() || 
        selectedTaskType.value == null || 
        dueDate.value == null ||
        dueTime.value == null ||
        selectedEmployees.isEmpty) {
      Get.snackbar(
        'Error',
        'Mohon lengkapi semua field yang diperlukan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    isLoading.value = true;
    
    try {
      String formattedDate = DateFormat('yyyy-MM-dd').format(dueDate.value!);
      String formattedTime = '${dueTime.value!.hour.toString().padLeft(2, '0')}:${dueTime.value!.minute.toString().padLeft(2, '0')}';
      
      String? fcmToken = _storageService.getFcmToken();
      
      final requestData = {
        'judul': titleController.text,
        'deskripsi': messageController.text,
        'jenis_penugasan': selectedTaskType.value,
        'karyawan_ids': selectedEmployees.toList(),
        'tanggal': formattedDate,
        'waktu': formattedTime,
        'admin_device_token': fcmToken ?? '',
        'device_type': deviceInfo['type'] ?? 'unknown',
        'device_name': deviceInfo['name'] ?? 'Unknown Device',
      };
      
      
      String? token = _storageService.getToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }

      final response = await http.post(
        Uri.parse('${BaseUrl.baseUrl}/penugasan/store'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );
      
      final jsonResponse = json.decode(response.body);
      
      if (response.statusCode != 201 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Terjadi kesalahan saat mengirim penugasan');
      }
      
      titleController.clear();
      messageController.clear();
      searchEmployeeController.clear();
      selectedTaskType.value = null;
      dueDate.value = null;
      dueTime.value = TimeOfDay(hour: 8, minute: 0);
      selectedEmployees.clear();
      
      Get.snackbar(
        'Sukses',
        'Penugasan berhasil dikirim',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan saat mengirim penugasan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}