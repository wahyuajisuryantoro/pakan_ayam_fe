import 'package:get/get.dart';

import '../controllers/jadwal_karyawan_controller.dart';

class JadwalKaryawanBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JadwalKaryawanController>(
      () => JadwalKaryawanController(),
    );
  }
}
