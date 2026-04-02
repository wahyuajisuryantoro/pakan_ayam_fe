
import 'package:get/get.dart';
import 'package:pakan_ayam/app/routes/app_pages.dart';

class KaryawanBottomNavigationController extends GetxController {
  var currentIndex = 0.obs;

  final List<String> routes = [
    Routes.HOME_KARYAWAN,
    Routes.NOTIFIKASI_KARYAWAN,
    Routes.JADWAL_KARYAWAN,
    // Routes.KARYAWAN_PROFILE,
  ];

  @override
  void onInit() {
    super.onInit();

    updateIndexBasedOnRoute(Get.currentRoute);
  }

  @override
  void onReady() {
    super.onReady();

    updateIndexBasedOnRoute(Get.currentRoute);
  }

  void updateIndexBasedOnRoute(String currentRoute) {
    for (int i = 0; i < routes.length; i++) {
      if (currentRoute.startsWith(routes[i])) {
        currentIndex.value = i;
        break;
      }
    }
  }

  void changePage(int index) {
    if (currentIndex.value != index) {
      currentIndex.value = index;
      Get.offNamed(routes[index]);
    }
  }
}
