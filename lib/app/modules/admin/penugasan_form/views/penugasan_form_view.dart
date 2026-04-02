import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:remixicon/remixicon.dart';
import '../controllers/penugasan_form_controller.dart';

class PenugasanFormView extends GetView<PenugasanFormController> {
  const PenugasanFormView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Formulir Penugasan',
          style: AppText.h5(color: AppColors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_s_line, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() => Stack(
            children: [
              _buildForm(context),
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
            ],
          )),
      bottomNavigationBar: _buildBottomBar(),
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
              'Buat Penugasan Baru',
              'Isi formulir berikut untuk menugaskan karyawan',
              Remix.file_user_line,
            ),

            const SizedBox(height: 20),

            // Task title field
            _buildFormLabel('Judul Penugasan', isRequired: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller.titleController,
              decoration: _inputDecoration(
                'Masukkan judul penugasan',
                Remix.edit_line,
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Judul penugasan harus diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // Task message field
            _buildFormLabel('Deskripsi Penugasan', isRequired: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller.messageController,
              decoration: _inputDecoration(
                'Masukkan rincian penugasan',
                Remix.text,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Deskripsi penugasan harus diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // Task type selection
            _buildFormLabel('Jenis Penugasan', isRequired: true),
            const SizedBox(height: 8),
            _buildTaskTypeSelector(),

            const SizedBox(height: 20),

            // Employee selection
            _buildFormLabel('Pilih Karyawan', isRequired: true),
            const SizedBox(height: 8),
            _buildEmployeeSelector(),

            const SizedBox(height: 20),

            // Due date selection
            _buildFormLabel('Tanggal Penyelesaian', isRequired: true),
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
                            controller.formattedDueDate,
                            style: AppText.p(
                              color: controller.dueDate.value == null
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
            _buildFormLabel('Waktu Penyelesaian', isRequired: true),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => controller.pickTime(context),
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
                        Remix.time_line,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(() => Text(
                            controller.formattedDueTime,
                            style: AppText.p(
                              color: controller.dueTime.value == null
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
                onPressed: controller.submitForm,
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
                      Remix.send_plane_fill,
                      size: 20,
                      color: AppColors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Kirim Penugasan',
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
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

  InputDecoration _inputDecoration(String hint, IconData icon,
      {EdgeInsetsGeometry? contentPadding}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.p(color: Colors.grey[500]),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          contentPadding ?? const EdgeInsets.symmetric(horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red[400]!, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red[400]!, width: 1.5),
      ),
    );
  }

  Widget _buildTaskTypeSelector() {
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
          for (int i = 0; i < controller.taskTypes.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1),
            _buildTaskTypeItem(controller.taskTypes[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskTypeItem(Map<String, String> taskType) {
    IconData getIcon() {
      switch (taskType['icon']) {
        case 'shopping_basket_2_line':
          return Remix.shopping_basket_2_line;
        case 'syringe_line':
          return Remix.syringe_line;
        case 'medicine_bottle_line':
          return Remix.medicine_bottle_line;
        case 'home_4_line':
          return Remix.home_4_line;
        default:
          return Remix.task_line;
      }
    }

    Color getColor() {
      switch (taskType['id']) {
        case 'pakan':
          return const Color(0xFFFF9800); // Orange for food
        case 'vaksin':
          return const Color(0xFF9C27B0); // Purple for vaccine
        case 'obat':
          return const Color(0xFF2196F3); // Blue for medicine
        case 'pemeliharaan':
          return const Color(0xFF4CAF50); // Green for maintenance
        default:
          return AppColors.primary;
      }
    }

    return Obx(() => InkWell(
          onTap: () => controller.selectTaskType(taskType['id']!),
          child: Padding(
            padding: AppResponsive.padding(all: 3),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: getColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    getIcon(),
                    color: getColor(),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    taskType['title']!,
                    style: AppText.p(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: controller.selectedTaskType.value == taskType['id']
                        ? getColor()
                        : Colors.grey[200],
                    border: Border.all(
                      color: controller.selectedTaskType.value == taskType['id']
                          ? getColor()
                          : Colors.grey[400]!,
                      width: 2,
                    ),
                  ),
                  child: controller.selectedTaskType.value == taskType['id']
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

  // Perbarui fungsi _buildEmployeeSelector pada PenugasanFormView.dart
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
}
