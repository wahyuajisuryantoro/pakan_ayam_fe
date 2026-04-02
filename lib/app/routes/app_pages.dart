import 'package:get/get.dart';

import '../modules/admin/home/bindings/home_binding.dart';
import '../modules/admin/home/views/home_view.dart';
import '../modules/admin/jadwal_admin/bindings/jadwal_admin_binding.dart';
import '../modules/admin/jadwal_admin/views/jadwal_admin_view.dart';
import '../modules/admin/manajemen_karyawan/daftar_karyawan/bindings/daftar_karyawan_binding.dart';
import '../modules/admin/manajemen_karyawan/daftar_karyawan/views/daftar_karyawan_view.dart';
import '../modules/admin/manajemen_karyawan/detail_karyawan/bindings/detail_karyawan_binding.dart';
import '../modules/admin/manajemen_karyawan/detail_karyawan/views/detail_karyawan_view.dart';
import '../modules/admin/manajemen_karyawan/tambah_karyawan/bindings/tambah_karyawan_binding.dart';
import '../modules/admin/manajemen_karyawan/tambah_karyawan/views/tambah_karyawan_view.dart';
import '../modules/admin/master_data/bindings/master_data_binding.dart';
import '../modules/admin/master_data/views/master_data_view.dart';
import '../modules/admin/pakan/bindings/pakan_binding.dart';
import '../modules/admin/pakan/views/pakan_view.dart';
import '../modules/admin/penugasan_form/bindings/penugasan_form_binding.dart';
import '../modules/admin/penugasan_form/views/penugasan_form_view.dart';
import '../modules/admin/profile_admin/bindings/profile_admin_binding.dart';
import '../modules/admin/profile_admin/views/profile_admin_view.dart';
import '../modules/karyawan/home_karyawan/bindings/home_karyawan_binding.dart';
import '../modules/karyawan/home_karyawan/views/home_karyawan_view.dart';
import '../modules/karyawan/jadwal_karyawan/bindings/jadwal_karyawan_binding.dart';
import '../modules/karyawan/jadwal_karyawan/views/jadwal_karyawan_view.dart';
import '../modules/karyawan/notifikasi_karyawan/bindings/notifikasi_karyawan_binding.dart';
import '../modules/karyawan/notifikasi_karyawan/views/notifikasi_karyawan_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/admin/notifikasi/bindings/notifikasi_binding.dart';
import '../modules/admin/notifikasi/views/notifikasi_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.PAKAN,
      page: () => const PakanView(),
      binding: PakanBinding(),
    ),
    GetPage(
      name: _Paths.HOME_KARYAWAN,
      page: () => const HomeKaryawanView(),
      binding: HomeKaryawanBinding(),
    ),
    GetPage(
      name: _Paths.PENUGASAN_FORM,
      page: () => const PenugasanFormView(),
      binding: PenugasanFormBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFIKASI_KARYAWAN,
      page: () => const NotifikasiKaryawanView(),
      binding: NotifikasiKaryawanBinding(),
    ),
    GetPage(
      name: _Paths.MASTER_DATA,
      page: () => const MasterDataView(),
      binding: MasterDataBinding(),
    ),
    GetPage(
      name: _Paths.JADWAL_ADMIN,
      page: () => const JadwalAdminView(),
      binding: JadwalAdminBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE_ADMIN,
      page: () => const ProfileAdminView(),
      binding: ProfileAdminBinding(),
    ),
    GetPage(
      name: _Paths.JADWAL_KARYAWAN,
      page: () => const JadwalKaryawanView(),
      binding: JadwalKaryawanBinding(),
    ),
    GetPage(
      name: _Paths.DAFTAR_KARYAWAN,
      page: () => const DaftarKaryawanView(),
      binding: DaftarKaryawanBinding(),
    ),
    GetPage(
      name: _Paths.TAMBAH_KARYAWAN,
      page: () => const TambahKaryawanView(),
      binding: TambahKaryawanBinding(),
    ),
    GetPage(
      name: _Paths.DETAIL_KARYAWAN,
      page: () => const DetailKaryawanView(),
      binding: DetailKaryawanBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFIKASI,
      page: () => const NotifikasiView(),
      binding: NotifikasiBinding(),
    ),
  ];
}
