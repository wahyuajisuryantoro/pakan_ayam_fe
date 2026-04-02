import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:pakan_ayam/app/widgets/admin/admin_bottom_navigation_view.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../utils/app_responsive.dart';
import '../controllers/master_data_controller.dart';

class MasterDataView extends GetView<MasterDataController> {
  const MasterDataView({super.key});
  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);
    
    return Scaffold(
      backgroundColor: AppColors.muted,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Master Data',
          style: AppText.h5(color: AppColors.white),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: controller.tabController,
          indicatorColor: AppColors.white,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withOpacity(0.7),
          tabs: const [
            Tab(
              icon: Icon(Remix.restaurant_line),
              text: 'Pakan',
            ),
            Tab(
              icon: Icon(Remix.medicine_bottle_line),
              text: 'Obat',
            ),
            Tab(
              icon: Icon(Remix.syringe_line),
              text: 'Vaksin',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: [
          _buildPakanForm(),
          _buildObatForm(),
          _buildVaksinForm(),
        ],
      ),
      bottomNavigationBar: AdminBottomNavigationBarView(),
    );
  }

  Widget _buildPakanForm() {
    return SingleChildScrollView(
      padding: AppResponsive.padding(all: 4),
      child: Form(
        key: controller.pakanFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Remix.restaurant_line,
              title: 'Data Pakan',
              subtitle: 'Tambah jenis pakan baru',
              color: AppColors.warning,
            ),
            
            SizedBox(height: AppResponsive.h(2)),
            
            _buildFormCard([
              _buildTextFormField(
                controller: controller.pakanJenisController,
                label: 'Jenis Pakan',
                hint: 'Contoh: Starter, Grower, Finisher',
                icon: Remix.price_tag_3_line,
                validator: (value) => controller.validateRequired(value, 'Jenis Pakan'),
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildTextFormField(
                controller: controller.pakanNamaController,
                label: 'Nama Pakan',
                hint: 'Contoh: Starter Feed Premium',
                icon: Remix.file_text_line,
                validator: (value) => controller.validateRequired(value, 'Nama Pakan'),
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildDropdownField(
                label: 'Satuan',
                hint: 'Pilih satuan',
                icon: Remix.scales_3_line,
                value: controller.selectedPakanSatuan,
                items: controller.satuanOptions,
                onChanged: (value) => controller.selectedPakanSatuan.value = value,
                validator: controller.validateSatuan,
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildTextFormField(
                controller: controller.pakanDeskripsiController,
                label: 'Deskripsi',
                hint: 'Deskripsi pakan (opsional)',
                icon: Remix.file_list_3_line,
                maxLines: 3,
              ),
            ]),
            
            SizedBox(height: AppResponsive.h(3)),
            
            _buildActionButtons(
              onSave: controller.savePakan,
              onClear: controller.clearPakanForm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObatForm() {
    return SingleChildScrollView(
      padding: AppResponsive.padding(all: 4),
      child: Form(
        key: controller.obatFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Remix.medicine_bottle_line,
              title: 'Data Obat',
              subtitle: 'Tambah jenis obat baru',
              color: AppColors.info,
            ),
            
            SizedBox(height: AppResponsive.h(2)),
            
            _buildFormCard([
              _buildTextFormField(
                controller: controller.obatJenisController,
                label: 'Jenis Obat',
                hint: 'Contoh: Antibiotik, Vitamin, Antiviral',
                icon: Remix.price_tag_3_line,
                validator: (value) => controller.validateRequired(value, 'Jenis Obat'),
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildTextFormField(
                controller: controller.obatNamaController,
                label: 'Nama Obat',
                hint: 'Contoh: Amoxicillin 500mg',
                icon: Remix.file_text_line,
                validator: (value) => controller.validateRequired(value, 'Nama Obat'),
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildDropdownField(
                label: 'Satuan',
                hint: 'Pilih satuan',
                icon: Remix.scales_3_line,
                value: controller.selectedObatSatuan,
                items: controller.satuanOptions,
                onChanged: (value) => controller.selectedObatSatuan.value = value,
                validator: controller.validateSatuan,
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildTextFormField(
                controller: controller.obatDeskripsiController,
                label: 'Deskripsi',
                hint: 'Deskripsi obat dan kegunaannya',
                icon: Remix.file_list_3_line,
                maxLines: 3,
              ),
            ]),
            
            SizedBox(height: AppResponsive.h(3)),
            
            _buildActionButtons(
              onSave: controller.saveObat,
              onClear: controller.clearObatForm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaksinForm() {
    return SingleChildScrollView(
      padding: AppResponsive.padding(all: 4),
      child: Form(
        key: controller.vaksinFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Remix.syringe_line,
              title: 'Data Vaksin',
              subtitle: 'Tambah jenis vaksin baru',
              color: AppColors.secondary,
            ),
            
            SizedBox(height: AppResponsive.h(2)),
            
            _buildFormCard([
              _buildTextFormField(
                controller: controller.vaksinJenisController,
                label: 'Jenis Vaksin',
                hint: 'Contoh: ND, Gumboro, AI',
                icon: Remix.price_tag_3_line,
                validator: (value) => controller.validateRequired(value, 'Jenis Vaksin'),
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildTextFormField(
                controller: controller.vaksinNamaController,
                label: 'Nama Vaksin',
                hint: 'Contoh: Vaksin Newcastle Disease',
                icon: Remix.file_text_line,
                validator: (value) => controller.validateRequired(value, 'Nama Vaksin'),
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildDropdownField(
                label: 'Satuan',
                hint: 'Pilih satuan',
                icon: Remix.scales_3_line,
                value: controller.selectedVaksinSatuan,
                items: controller.satuanOptions,
                onChanged: (value) => controller.selectedVaksinSatuan.value = value,
                validator: controller.validateSatuan,
              ),
              
              SizedBox(height: AppResponsive.h(2)),
              
              _buildTextFormField(
                controller: controller.vaksinDeskripsiController,
                label: 'Deskripsi',
                hint: 'Deskripsi vaksin dan kegunaannya',
                icon: Remix.file_list_3_line,
                maxLines: 3,
              ),
            ]),
            
            SizedBox(height: AppResponsive.h(3)),
            
            _buildActionButtons(
              onSave: controller.saveVaksin,
              onClear: controller.clearVaksinForm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: AppResponsive.padding(all: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: AppResponsive.padding(all: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: AppResponsive.sp(24),
            ),
          ),
          SizedBox(width: AppResponsive.w(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.h6(color: color),
                ),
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

  Widget _buildFormCard(List<Widget> children) {
    return Container(
      padding: AppResponsive.padding(all: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.pSmallBold(color: AppColors.dark),
        ),
        SizedBox(height: AppResponsive.h(1)),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.danger),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required IconData icon,
    required RxnString value,
    required RxList<String> items,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.pSmallBold(color: AppColors.dark),
        ),
        SizedBox(height: AppResponsive.h(1)),
        Obx(() => DropdownButtonFormField<String>(
          value: value.value,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.danger),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        )),
      ],
    );
  }

  Widget _buildActionButtons({
    required VoidCallback onSave,
    required VoidCallback onClear,
  }) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Remix.delete_bin_line, color: AppColors.danger,),
            label: Text('Bersihkan', style: AppText.button(color: AppColors.danger),),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              padding: AppResponsive.padding(vertical: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        SizedBox(width: AppResponsive.w(3)),
        Expanded(
          flex: 2,
          child: Obx(() => ElevatedButton.icon(
            onPressed: controller.isLoading.value ? null : onSave,
            icon: controller.isLoading.value
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                    ),
                  )
                : const Icon(Remix.save_line, color: AppColors.white,),
            label: Text(controller.isLoading.value ? 'Menyimpan...' : 'Simpan', style: AppText.button(color: AppColors.white),),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: AppResponsive.padding(vertical: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          )),
        ),
      ],
    );
  }
}
