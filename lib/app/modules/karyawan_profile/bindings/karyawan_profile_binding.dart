import 'package:get/get.dart';

import '../controllers/karyawan_profile_controller.dart';

class KaryawanProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KaryawanProfileController>(
      () => KaryawanProfileController(),
    );
  }
}
