import 'package:get/get.dart';

import '../controllers/penugasan_form_controller.dart';

class PenugasanFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PenugasanFormController>(
      () => PenugasanFormController(),
    );
  }
}
