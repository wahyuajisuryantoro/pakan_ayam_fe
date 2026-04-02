import 'package:get/get.dart';

import '../controllers/jadwal_admin_controller.dart';

class JadwalAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JadwalAdminController>(
      () => JadwalAdminController(),
    );
  }
}
