import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:remixicon/remixicon.dart';
import '../controllers/daftar_karyawan_controller.dart';

class DaftarKaryawanView extends GetView<DaftarKaryawanController> {
  const DaftarKaryawanView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Daftar Karyawan',
          style: AppText.h5(color: AppColors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.fetchKaryawan,
            icon: const Icon(
              Icons.refresh,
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
        onRefresh: controller.fetchKaryawan,
        color: AppColors.primary,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          }

          return Column(
            children: [
              // Search header
              Container(
                padding: AppResponsive.padding(all: 4),
                color: Colors.white,
                child: Column(
                  children: [
                    // Search bar
                    TextField(
                      controller: controller.searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari nama, alamat, atau kontak...',
                        hintStyle: AppText.pSmall(color: Colors.grey),
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.grey),
                        suffixIcon: controller.searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  controller.searchController.clear();
                                },
                                icon:
                                    const Icon(Icons.clear, color: Colors.grey),
                              )
                            : const SizedBox.shrink(),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Summary
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          color: Colors.grey[600],
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${controller.filteredKaryawanList.length} dari ${controller.karyawanList.length} karyawan',
                          style: AppText.small(color: Colors.grey[600]),
                        ),
                        const Spacer(),
                        Container(
                          padding:
                              AppResponsive.padding(horizontal: 2, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Admin',
                            style: AppText.small(color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // List content
              Expanded(
                child: controller.filteredKaryawanList.isEmpty
                    ? Center(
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
                                  Icons.person_search,
                                  size: 60,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                controller.searchController.text.isNotEmpty
                                    ? 'Karyawan Tidak Ditemukan'
                                    : 'Belum Ada Karyawan',
                                style: AppText.h5(),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                controller.searchController.text.isNotEmpty
                                    ? 'Tidak ada karyawan yang sesuai dengan pencarian "${controller.searchController.text}"'
                                    : 'Belum ada karyawan yang terdaftar.\nTambahkan karyawan baru untuk memulai.',
                                textAlign: TextAlign.center,
                                style: AppText.p(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 24),
                              if (controller.searchController.text.isEmpty)
                                ElevatedButton.icon(
                                  onPressed: controller.goToAddKaryawan,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: AppResponsive.padding(
                                        horizontal: 6, vertical: 3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.add),
                                  label: Text(
                                    'Tambah Karyawan',
                                    style: AppText.p(color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: AppResponsive.padding(all: 4),
                        itemCount: controller.filteredKaryawanList.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final karyawan =
                              controller.filteredKaryawanList[index];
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
                            child: InkWell(
                              onTap: () => controller.goToDetail(karyawan),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: AppResponsive.padding(all: 4),
                                child: Row(
                                  children: [
                                    // Avatar
                                    CircleAvatar(
                                      radius: 28,
                                      backgroundColor: Colors.primaries[
                                              index % Colors.primaries.length]
                                          .withOpacity(0.2),
                                      backgroundImage:
                                          karyawan['gambar'] != null
                                              ? NetworkImage(karyawan['gambar'])
                                              : null,
                                      child: karyawan['gambar'] == null
                                          ? Text(
                                              karyawan['name']
                                                          ?.toString()
                                                          .isNotEmpty ==
                                                      true
                                                  ? karyawan['name']
                                                      .toString()
                                                      .substring(0, 1)
                                                      .toUpperCase()
                                                  : '?',
                                              style: TextStyle(
                                                color: Colors.primaries[index %
                                                    Colors.primaries.length],
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )
                                          : null,
                                    ),

                                    const SizedBox(width: 16),

                                    // Content
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Name
                                          Text(
                                            karyawan['name'] ?? 'Tanpa Nama',
                                            style: AppText.p(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),

                                          const SizedBox(height: 4),

                                          // Contact
                                          if (karyawan['kontak'] != null) ...[
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.phone,
                                                  size: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  controller.formatKontak(
                                                      karyawan['kontak']),
                                                  style: AppText.small(
                                                      color: Colors.grey[600]),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                          ],

                                          // Address
                                          if (karyawan['alamat'] != null) ...[
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  size: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    karyawan['alamat'],
                                                    style: AppText.small(
                                                        color:
                                                            Colors.grey[600]),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                          ],

                                          // Active date
                                          if (karyawan['tgl_aktif'] !=
                                              null) ...[
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_today,
                                                  size: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Aktif: ${controller.formatDate(karyawan['tgl_aktif'])}',
                                                  style: AppText.small(
                                                      color: Colors.grey[600]),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    // Actions
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        switch (value) {
                                          case 'detail':
                                            controller.goToDetail(karyawan);
                                            break;
                                          case 'delete':
                                            controller.deleteKaryawan(karyawan);
                                            break;
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          value: 'detail',
                                          child: Row(
                                            children: [
                                              Icon(Icons.visibility,
                                                  color: AppColors.primary),
                                              const SizedBox(width: 8),
                                              Text('Lihat Detail'),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete,
                                                  color: AppColors.danger),
                                              const SizedBox(width: 8),
                                              Text('Hapus'),
                                            ],
                                          ),
                                        ),
                                      ],
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.more_vert,
                                          color: Colors.grey[600],
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.goToAddKaryawan,
        backgroundColor: AppColors.primary,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
