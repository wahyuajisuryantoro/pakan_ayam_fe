import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:pakan_ayam/app/widgets/admin/admin_bottom_navigation_view.dart';
import 'package:remixicon/remixicon.dart';
import '../controllers/jadwal_admin_controller.dart';

class JadwalAdminView extends GetView<JadwalAdminController> {
  const JadwalAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);
return Scaffold(
  backgroundColor: Colors.grey[50],
  appBar: AppBar(
    backgroundColor: AppColors.primary,
    elevation: 0,
    title: Text(
      'Buat Jadwal',
      style: AppText.h5(color: AppColors.white),
    ),
    centerTitle: true,
  ),
  body: Obx(
    () => Stack(
      children: [
        // Form content dengan padding bottom untuk memberi ruang tombol
        Padding(
          padding: const EdgeInsets.only(bottom: 100), // Ruang untuk tombol
          child: _buildForm(context),
        ),
        
        // Loading overlay
        if (controller.isLoading.value)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ),
        
        // Tombol di bagian bawah
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: AppResponsive.padding(horizontal: 2, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: AppResponsive.padding(vertical: 2),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: AppText.p(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: controller.submitJadwal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: AppResponsive.padding(vertical: 2),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Remix.calendar_check_line,
                            size: 20,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Buat Jadwal',
                            style: AppText.p(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  ),
  bottomNavigationBar: AdminBottomNavigationBarView(),
);
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: AppResponsive.padding(horizontal: 4, vertical: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Form title and description
            _buildSectionHeader(
              'Buat Jadwal Baru',
              'Atur jadwal pakan, obat, dan vaksin untuk ayam',
              Remix.calendar_schedule_line,
            ),

            const SizedBox(height: 20),

            // Periode selection
            _buildFormLabel('Pilih Periode', isRequired: true),
            const SizedBox(height: 8),
            _buildPeriodeSelector(),

            const SizedBox(height: 20),

            // Date selection
            _buildFormLabel('Tanggal Penjadwalan', isRequired: true),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => controller.pickDate(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: AppResponsive.padding(horizontal: 4, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Remix.calendar_event_line,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(() => Text(
                            controller.formattedSelectedDate,
                            style: AppText.p(
                              color: controller.selectedDate.value == null
                                  ? Colors.grey[600]
                                  : Colors.black,
                            ),
                          )),
                    ),
                    const Icon(
                      Remix.arrow_down_s_line,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Employee selection
            _buildFormLabel('Pilih Karyawan', isRequired: true),
            const SizedBox(height: 8),
            _buildEmployeeSelector(),

            const SizedBox(height: 20),

            // Jadwal Activities
            _buildActivitiesSection(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: AppResponsive.padding(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  padding: AppResponsive.padding(vertical: 2),
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Batal',
                  style: AppText.p(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: controller.submitJadwal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: AppResponsive.padding(vertical: 2),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Remix.calendar_check_line,
                      size: 20,
                      color: AppColors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Buat Jadwal',
                      style: AppText.p(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, IconData icon) {
    return Container(
      padding: AppResponsive.padding(all: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            child: Icon(
              icon,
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
                  title,
                  style: AppText.h5(),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppText.pSmall(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          label,
          style: AppText.p(),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          const Text(
            '*',
            style: TextStyle(
              color: Colors.red,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPeriodeSelector() {
    return Obx(() => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: controller.isLoadingPeriodes.value
              ? Container(
                  padding: AppResponsive.padding(all: 4),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                )
              : controller.periodes.isEmpty
                  ? Padding(
                      padding: AppResponsive.padding(all: 4),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Remix.calendar_close_line,
                              size: 40,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Tidak ada periode tersedia',
                              style: AppText.p(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (int i = 0;
                            i < controller.periodes.length;
                            i++) ...[
                          if (i > 0) const Divider(height: 1, thickness: 1),
                          _buildPeriodeItem(controller.periodes[i]),
                        ],
                      ],
                    ),
        ));
  }

  Widget _buildPeriodeItem(Map<String, dynamic> periode) {
    return Obx(() => InkWell(
          onTap: () => controller.selectedPeriode.value = periode,
          child: Padding(
            padding: AppResponsive.padding(all: 3),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Remix.calendar_2_line,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        periode['display_text'] ?? 'Periode ${periode['id'] ?? ''}',
                        style: AppText.p(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${periode['status'] ?? 'Aktif'}',
                        style: AppText.small(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        controller.selectedPeriode.value?['id'] == periode['id']
                            ? AppColors.primary
                            : Colors.grey[200],
                    border: Border.all(
                      color: controller.selectedPeriode.value?['id'] ==
                              periode['id']
                          ? AppColors.primary
                          : Colors.grey[400]!,
                      width: 2,
                    ),
                  ),
                  child:
                      controller.selectedPeriode.value?['id'] == periode['id']
                          ? const Icon(
                              Remix.check_line,
                              color: Colors.white,
                              size: 16,
                            )
                          : null,
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildEmployeeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: AppResponsive.padding(horizontal: 3, vertical: 2),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.searchEmployeeController,
                    decoration: InputDecoration(
                      hintText: 'Cari karyawan...',
                      hintStyle: AppText.pSmall(color: Colors.grey),
                      prefixIcon:
                          const Icon(Remix.search_line, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: controller.selectAllEmployees,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Obx(() {
                      final allSelected = controller.selectedEmployees.length ==
                          controller.allEmployees.length;
                      return Text(
                        allSelected ? 'Batal Pilih' : 'Pilih Semua',
                        style: AppText.small(
                          color: AppColors.primary,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          Obx(() => Padding(
                padding: AppResponsive.padding(horizontal: 3, bottom: 2),
                child: Row(
                  children: [
                    const Icon(
                      Remix.user_3_line,
                      color: Colors.grey,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      controller.selectedEmployeeCount,
                      style: AppText.small(
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              )),

          const Divider(height: 1, thickness: 1),

          // Loading state
          Obx(() => controller.isLoadingKaryawan.value
              ? Container(
                  padding: AppResponsive.padding(all: 4),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                )
              : const SizedBox.shrink()),

          // Empty state
          Obx(() => !controller.isLoadingKaryawan.value &&
                  controller.filteredEmployees.isEmpty
              ? Padding(
                  padding: AppResponsive.padding(all: 4),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Remix.search_2_line,
                          size: 40,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Karyawan tidak ditemukan',
                          style: AppText.p(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink()),

          // Employee list
          Obx(() => !controller.isLoadingKaryawan.value &&
                  controller.filteredEmployees.isNotEmpty
              ? ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: controller.filteredEmployees.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, thickness: 1),
                  itemBuilder: (context, index) {
                    final employee = controller.filteredEmployees[index];
                    return _buildEmployeeItem(employee, index);
                  },
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildEmployeeItem(Map<String, dynamic> employee, int index) {
    return Obx(() => InkWell(
          onTap: () => controller.toggleEmployeeSelection(employee['id']),
          child: Padding(
            padding: AppResponsive.padding(all: 3),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors
                      .primaries[index % Colors.primaries.length]
                      .withOpacity(0.2),
                  child: Text(
                    employee['name'].toString().isNotEmpty
                        ? employee['name']
                            .toString()
                            .substring(0, 1)
                            .toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: Colors.primaries[index % Colors.primaries.length],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee['name'] ?? 'Tanpa Nama',
                        style: AppText.p(),
                      ),
                      if (employee['email'] != null &&
                          employee['email'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          employee['email'],
                          style: AppText.small(color: Colors.grey[600]),
                        ),
                      ],
                      if (employee['kontak'] != null &&
                          employee['kontak'].toString().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          employee['kontak'],
                          style: AppText.small(color: Colors.grey[600]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Checkbox(
                  value: controller.selectedEmployees.contains(employee['id']),
                  onChanged: (_) =>
                      controller.toggleEmployeeSelection(employee['id']),
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildActivitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFormLabel('Aktivitas Jadwal', isRequired: true),
        const SizedBox(height: 8),
        Text(
          'Tambahkan minimal satu aktivitas untuk dijadwalkan',
          style: AppText.small(color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),

        // Jadwal Pakan
        _buildActivityCard(
          title: 'Jadwal Pakan',
          icon: Remix.restaurant_line,
          color: const Color(0xFFFF9800),
          items: controller.jadwalPakan,
          onAdd: controller.addJadwalPakan,
          onRemove: controller.removeJadwalPakan,
          buildItem: _buildPakanItem,
        ),

        const SizedBox(height: 16),

        // Jadwal Obat
        _buildActivityCard(
          title: 'Jadwal Obat',
          icon: Remix.medicine_bottle_line,
          color: const Color(0xFF2196F3),
          items: controller.jadwalObat,
          onAdd: controller.addJadwalObat,
          onRemove: controller.removeJadwalObat,
          buildItem: _buildObatItem,
        ),

        const SizedBox(height: 16),

        // Jadwal Vaksin
        _buildActivityCard(
          title: 'Jadwal Vaksin',
          icon: Remix.syringe_line,
          color: const Color(0xFF9C27B0),
          items: controller.jadwalVaksin,
          onAdd: controller.addJadwalVaksin,
          onRemove: controller.removeJadwalVaksin,
          buildItem: _buildVaksinItem,
        ),
      ],
    );
  }

  Widget _buildActivityCard({
    required String title,
    required IconData icon,
    required Color color,
    required RxList<Map<String, dynamic>> items,
    required VoidCallback onAdd,
    required Function(int) onRemove,
    required Widget Function(Map<String, dynamic>, int, Function(int))
        buildItem,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: AppResponsive.padding(all: 3),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.p(),
                  ),
                ),
                IconButton(
                  onPressed: onAdd,
                  icon: Icon(
                    Remix.add_circle_line,
                    color: color,
                  ),
                  tooltip: 'Tambah $title',
                ),
              ],
            ),
          ),
          Obx(() => items.isEmpty
              ? Padding(
                  padding: AppResponsive.padding(all: 3),
                  child: Text(
                    'Belum ada $title yang ditambahkan',
                    style: AppText.small(color: Colors.grey[600]),
                  ),
                )
              : ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, thickness: 1),
                  itemBuilder: (context, index) {
                    return buildItem(items[index], index, onRemove);
                  },
                )),
        ],
      ),
    );
  }

  Widget _buildPakanItem(
      Map<String, dynamic> item, int index, Function(int) onRemove) {
    return Padding(
      padding: AppResponsive.padding(all: 3),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Obx(() => DropdownButtonFormField<int>(
                  value: item['pakan_id'],
                  decoration: InputDecoration(
                    labelText: 'Pilih Pakan',
                    labelStyle: AppText.small(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: controller.pakanList.map((pakan) {
                    return DropdownMenuItem<int>(
                      value: pakan['id'],
                      child: Text(
                        pakan['nama_pakan'] ?? 'Pakan ${pakan['id']}',
                        style: AppText.small(),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    item['pakan_id'] = value;
                  },
                )),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: item['jumlah_pakan'].toString(),
              decoration: InputDecoration(
                labelText: 'Jumlah',
                labelStyle: AppText.small(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                item['jumlah_pakan'] = int.tryParse(value) ?? 1;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: item['waktu'],
              decoration: InputDecoration(
                labelText: 'Waktu',
                labelStyle: AppText.small(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onChanged: (value) {
                item['waktu'] = value;
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => onRemove(index),
            icon: const Icon(
              Remix.delete_bin_line,
              color: Colors.red,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObatItem(
      Map<String, dynamic> item, int index, Function(int) onRemove) {
    return Padding(
      padding: AppResponsive.padding(all: 3),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Obx(() => DropdownButtonFormField<int>(
                  value: item['obat_id'],
                  decoration: InputDecoration(
                    labelText: 'Pilih Obat',
                    labelStyle: AppText.small(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: controller.obatList.map((obat) {
                    return DropdownMenuItem<int>(
                      value: obat['id'],
                      child: Text(
                        obat['nama_obat'] ?? 'Obat ${obat['id']}',
                        style: AppText.small(),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    item['obat_id'] = value;
                  },
                )),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: item['jumlah_obat'].toString(),
              decoration: InputDecoration(
                labelText: 'Jumlah',
                labelStyle: AppText.small(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                item['jumlah_obat'] = int.tryParse(value) ?? 1;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: item['waktu'],
              decoration: InputDecoration(
                labelText: 'Waktu',
                labelStyle: AppText.small(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onChanged: (value) {
                item['waktu'] = value;
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => onRemove(index),
            icon: const Icon(
              Remix.delete_bin_line,
              color: Colors.red,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaksinItem(
      Map<String, dynamic> item, int index, Function(int) onRemove) {
    return Padding(
      padding: AppResponsive.padding(all: 3),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Obx(() => DropdownButtonFormField<int>(
                  value: item['vaksin_id'],
                  decoration: InputDecoration(
                    labelText: 'Pilih Vaksin',
                    labelStyle: AppText.small(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: controller.vaksinList.map((vaksin) {
                    return DropdownMenuItem<int>(
                      value: vaksin['id'],
                      child: Text(
                        vaksin['nama_vaksin'] ?? 'Vaksin ${vaksin['id']}',
                        style: AppText.small(),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    item['vaksin_id'] = value;
                  },
                )),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: item['jumlah_vaksin'].toString(),
              decoration: InputDecoration(
                labelText: 'Jumlah',
                labelStyle: AppText.small(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                item['jumlah_vaksin'] = int.tryParse(value) ?? 1;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: item['waktu'],
              decoration: InputDecoration(
                labelText: 'Waktu',
                labelStyle: AppText.small(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onChanged: (value) {
                item['waktu'] = value;
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => onRemove(index),
            icon: const Icon(
              Remix.delete_bin_line,
              color: Colors.red,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
