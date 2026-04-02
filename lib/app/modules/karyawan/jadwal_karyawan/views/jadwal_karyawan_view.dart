import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:pakan_ayam/app/widgets/admin/karyawan_bottom_navigation_view.dart';
import '../controllers/jadwal_karyawan_controller.dart';

class JadwalKaryawanView extends GetView<JadwalKaryawanController> {
  const JadwalKaryawanView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Jadwal Hari Ini',
          style: AppText.h5(color: AppColors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.fetchJadwalHariIni,
            icon: const Icon(
              Icons.refresh,
              color: AppColors.white,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.fetchJadwalHariIni,
        color: AppColors.primary,
        child: _buildBody(),
      ),
      bottomNavigationBar: KaryawanBottomNavigationView(),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isLoadingJadwal.value) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        );
      }

      if (controller.jadwalHariIni.isEmpty) {
        return _buildEmptyState();
      }

      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppResponsive.padding(all: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date header
            _buildDateHeader(),

            const SizedBox(height: 20),

            // Jadwal list
            _buildJadwalList(),

            const SizedBox(height: 20),
          ],
        ),
      );
    });
  }

  Widget _buildJadwalList() {
    return Obx(() => Column(
          children: controller.jadwalHariIni
              .map((jadwal) => Column(
                    children: [
                      _buildJadwalCard(jadwal),
                      const SizedBox(height: 16),
                    ],
                  ))
              .toList(),
        ));
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: AppResponsive.padding(all: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tidak Ada Jadwal',
              style: AppText.h5(),
            ),
            const SizedBox(height: 12),
            Text(
              'Tidak ada jadwal pemeliharaan untuk hari ini.\nSilakan cek kembali nanti.',
              textAlign: TextAlign.center,
              style: AppText.p(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.fetchJadwalHariIni,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: AppResponsive.padding(horizontal: 6, vertical: 3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: Text(
                'Muat Ulang',
                style: AppText.p(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeader() {
    return Container(
      width: double.infinity,
      padding: AppResponsive.padding(all: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_today,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jadwal Pemeliharaan',
                  style: AppText.h6(),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.formattedToday,
                  style: AppText.pSmall(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: AppResponsive.padding(horizontal: 3, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Obx(() => Text(
                  '${controller.jadwalHariIni.length} Jadwal',
                  style: AppText.small(color: AppColors.success),
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildJadwalCard(Map<String, dynamic> jadwal) {
    final items = List<Map<String, dynamic>>.from(jadwal['items'] ?? []);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: AppResponsive.padding(all: 4),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.schedule,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jadwal #${jadwal['jadwal_id']}',
                        style: AppText.p(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${items.length} aktivitas',
                        style: AppText.small(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: AppResponsive.padding(horizontal: 2, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Hari Ini',
                    style: AppText.small(color: AppColors.info),
                  ),
                ),
              ],
            ),
          ),

          if (items.isNotEmpty) ...[
            const Divider(height: 1, thickness: 1),

            // Activities
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, thickness: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildActivityItem(item);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> item) {
    final type = item['type'] ?? '';
    final nama = item['nama'] ?? '';
    final jumlah = item['jumlah_digunakan'] ?? 0;
    final satuan = item['satuan'] ?? '';
    final waktu = item['waktu'] ?? ''; // SUDAH FORMAT INDONESIA DARI BACKEND
    final stokSaatIni = item['stok_saat_ini'] ?? 0;

    return InkWell(
      onTap: () => controller.showUpdateStockDialog(item),
      child: Padding(
        padding: AppResponsive.padding(all: 4),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _getItemColor(type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getItemIcon(type),
                color: _getItemColor(type),
                size: 22,
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        type.toUpperCase(),
                        style: AppText.small(
                          color: _getItemColor(type),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        waktu, // LANGSUNG TAMPILKAN (SUDAH FORMAT INDONESIA)
                        style: AppText.small(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nama,
                    style: AppText.p(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding:
                            AppResponsive.padding(horizontal: 2, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Jadwal: $jumlah $satuan',
                          style: AppText.small(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding:
                            AppResponsive.padding(horizontal: 2, vertical: 1),
                        decoration: BoxDecoration(
                          color: stokSaatIni >= jumlah
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Stok: $stokSaatIni $satuan',
                          style: AppText.small(
                            color: stokSaatIni >= jumlah
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Action button
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.edit,
                color: AppColors.primary,
                size: 16,
              ),
            ),
          ],
        ),
      ),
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
}
