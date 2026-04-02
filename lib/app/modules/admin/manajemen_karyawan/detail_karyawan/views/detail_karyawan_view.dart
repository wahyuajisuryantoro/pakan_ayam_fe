import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:remixicon/remixicon.dart';

import '../controllers/detail_karyawan_controller.dart';

class DetailKaryawanView extends GetView<DetailKaryawanController> {
  const DetailKaryawanView({super.key});
 @override
Widget build(BuildContext context) {
  AppResponsive().init(context);
  
  return Scaffold(
    backgroundColor: Colors.grey[50],
    appBar: AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: Text(
        'Detail Karyawan',
        style: AppText.h5(color: AppColors.white),
      ),
      centerTitle: true,
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'delete') {
              controller.deleteKaryawan();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: AppColors.danger),
                  const SizedBox(width: 8),
                  Text('Hapus Karyawan', style: AppText.button(color: AppColors.dark),),
                ],
              ),
            ),
          ],
          icon: const Icon(
            Icons.more_vert,
            color: AppColors.white,
          ),
        ),
      ],
       leading: IconButton(
            onPressed: Get.back,
            icon: Icon(
              Remix.arrow_left_s_line,
              color: AppColors.white,
            )),
    ),
    body: RefreshIndicator(
      onRefresh: () async {
        if (controller.karyawanData.value != null) {
          await controller.fetchDetailKaryawan(controller.karyawanData.value!['id']);
        }
      },
      color: AppColors.primary,
      child: Obx(() {
        if (controller.isLoading.value && controller.karyawanData.value == null) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        if (controller.karyawanData.value == null) {
          return Center(
            child: Padding(
              padding: AppResponsive.padding(all: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: AppColors.danger,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    'Data Tidak Ditemukan',
                    style: AppText.h5(),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Text(
                    'Data karyawan tidak dapat dimuat.\nSilakan coba lagi atau kembali ke halaman sebelumnya.',
                    textAlign: TextAlign.center,
                    style: AppText.p(color: Colors.grey[600]),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  ElevatedButton.icon(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: AppResponsive.padding(horizontal: 6, vertical: 3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(
                      'Kembali',
                      style: AppText.p(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final data = controller.karyawanData.value!;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppResponsive.padding(all: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile header
              Container(
                width: double.infinity,
                padding: AppResponsive.padding(all: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Loading indicator
                    if (controller.isLoading.value)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                      ),
                    
                    // Avatar
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.1),
                            AppColors.primaryLight2.withOpacity(0.1),
                          ],
                        ),
                      ),
                      child: data['gambar'] != null
                          ? ClipOval(
                              child: Image.network(
                                data['gambar'],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary.withOpacity(0.1),
                                  ),
                                  child: Center(
                                    child: Text(
                                      data['name']?.toString().isNotEmpty == true
                                          ? data['name'].toString().substring(0, 1).toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withOpacity(0.1),
                              ),
                              child: Center(
                                child: Text(
                                  data['name']?.toString().isNotEmpty == true
                                      ? data['name'].toString().substring(0, 1).toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Name
                    Text(
                      data['name'] ?? 'Tanpa Nama',
                      style: AppText.h4(),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Role badge
                    Container(
                      padding: AppResponsive.padding(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Karyawan',
                        style: AppText.small(color: AppColors.primary),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Quick info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bergabung',
                              style: AppText.small(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.formatDate(data['created_at']),
                              style: AppText.small(),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                        Container(width: 1, height: 40, color: Colors.grey[300]),
                        Column(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Aktif',
                              style: AppText.small(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.formatDurasiAktif(data['tgl_aktif']),
                              style: AppText.small(),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Contact card
              Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.contact_phone,
                            color: AppColors.info,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Informasi Kontak',
                          style: AppText.h6(),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Contact info
                    InkWell(
                      onTap: data['kontak'] != null 
                          ? () => controller.copyToClipboard(data['kontak'].toString(), 'Nomor telepon')
                          : null,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.phone,
                              color: Colors.grey[600],
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nomor Telepon',
                                    style: AppText.small(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    controller.formatKontak(data['kontak']),
                                    style: AppText.p(),
                                  ),
                                ],
                              ),
                            ),
                            if (data['kontak'] != null) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.copy,
                                color: Colors.grey[400],
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    InkWell(
                      onTap: data['alamat'] != null 
                          ? () => controller.copyToClipboard(data['alamat'], 'Alamat')
                          : null,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.grey[600],
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Alamat',
                                    style: AppText.small(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    data['alamat'] ?? '-',
                                    style: AppText.p(),
                                  ),
                                ],
                              ),
                            ),
                            if (data['alamat'] != null) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.copy,
                                color: Colors.grey[400],
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Activity card
              Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.assignment,
                            color: AppColors.success,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Informasi Aktivitas',
                          style: AppText.h6(),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Activity items
                    Row(
                      children: [
                        Icon(
                          Icons.work,
                          color: AppColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status Karyawan',
                                style: AppText.small(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Aktif',
                                style: AppText.p(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Icon(
                          Icons.event,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tanggal Mulai Aktif',
                                style: AppText.small(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                controller.formatDate(data['tgl_aktif']),
                                style: AppText.p(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Icon(
                          Icons.update,
                          color: Colors.grey[600]!,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Terakhir Diperbarui',
                                style: AppText.small(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                controller.formatDate(data['updated_at']),
                                style: AppText.p(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Action button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: controller.isDeleting.value 
                            ? null 
                            : controller.deleteKaryawan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                          padding: AppResponsive.padding(vertical: 3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: controller.isDeleting.value
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Icon(Remix.delete_bin_line, color: AppColors.white,),
                        label: Text(
                          controller.isDeleting.value ? 'Menghapus...' : 'Hapus Karyawan',
                          style: AppText.button(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    ),
  );
}
}
