import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/routes/app_pages.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:pakan_ayam/app/widgets/admin/admin_bottom_navigation_view.dart';
import 'package:remixicon/remixicon.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Dashboard Admin',
          style: AppText.h5(color: AppColors.white),
        ),
        centerTitle: false,
        actions: [
          Obx(() => Stack(
                children: [
                  IconButton(
                    icon: const Icon(Remix.notification_3_line,
                        color: AppColors.white),
                    onPressed: controller.viewAllNotifications,
                  ),
                  if (controller.unreadNotifications.value > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${controller.unreadNotifications.value}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              )),
          IconButton(
            icon: const Icon(Remix.logout_circle_line, color: AppColors.white),
            onPressed: controller.confirmLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Obx(
          () => controller.isLoadingDashboard.value
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: controller.refreshDashboardData,
                  color: AppColors.primary,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: AppResponsive.padding(all: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, Color(0xFF1E5FAA)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: -20,
                                  right: -20,
                                  child: Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: -40,
                                  left: -30,
                                  child: Container(
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: AppResponsive.padding(all: 4),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Selamat Datang,',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Obx(() => Text(
                                                  controller.userName.value
                                                          .isEmpty
                                                      ? 'Loading...'
                                                      : controller
                                                          .userName.value,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 0.5,
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black
                                                            .withOpacity(0.15),
                                                        blurRadius: 4,
                                                        offset:
                                                            const Offset(0, 2),
                                                      ),
                                                    ],
                                                  ),
                                                )),
                                            const SizedBox(height: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Remix.mail_fill,
                                                    color: Colors.white,
                                                    size: 14,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: Obx(() => Text(
                                                          controller.userEmail
                                                                  .value.isEmpty
                                                              ? 'Loading...'
                                                              : controller
                                                                  .userEmail
                                                                  .value,
                                                          style: TextStyle(
                                                            color: Colors.white
                                                                .withOpacity(
                                                                    0.9),
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        )),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Icon(
                                                    Remix.calendar_2_fill,
                                                    color: Colors.white,
                                                    size: 14,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Obx(() => Text(
                                                      controller
                                                          .currentDate.value,
                                                      style: TextStyle(
                                                        color: Colors.white
                                                            .withOpacity(0.9),
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    )),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  top: 20,
                                  right: 20,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppColors.success,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.success
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Remix.checkbox_circle_fill,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Obx(() => Text(
                                              controller.isAdmin.value
                                                  ? 'Admin'
                                                  : 'User',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () {
                              Get.toNamed(Routes.DAFTAR_KARYAWAN);
                            },
                            icon: const Icon(
                              Remix.user_add_line,
                              color: AppColors.white,
                            ),
                            label: Text(
                              'Daftar Karyawan',
                              style: AppText.p(color: AppColors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: AppColors.white,
                              padding: AppResponsive.padding(
                                horizontal: 4,
                                vertical: 3,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              minimumSize: const Size(double.infinity, 0),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Statistik Sistem',
                            style: AppText.h5(),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Obx(() => _buildStatCard(
                                      icon: Remix.user_3_line,
                                      title: 'Karyawan',
                                      value: controller.totalKaryawan.value,
                                      color: AppColors.primary,
                                    )),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Obx(() => _buildStatCard(
                                      icon: Remix.shopping_basket_2_line,
                                      title: 'Jenis Pakan',
                                      value: controller.totalPakan.value,
                                      color: AppColors.warning,
                                    )),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Obx(() => _buildStatCard(
                                      icon: Remix.first_aid_kit_line,
                                      title: 'Jenis Obat',
                                      value: controller.totalObat.value,
                                      color: AppColors.success,
                                    )),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Obx(() => _buildStatCard(
                                      icon: Remix.syringe_line,
                                      title: 'Jenis Vaksin',
                                      value: controller.totalVaksin.value,
                                      color: AppColors.info,
                                    )),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Obx(() => _buildStatCard(
                                      icon: Remix.calendar_schedule_line,
                                      title: 'Total Jadwal',
                                      value: controller.totalJadwal.value,
                                      color: AppColors.secondary,
                                    )),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Notifikasi Hari Ini',
                                style: AppText.h5(),
                              ),
                              TextButton(
                                onPressed: controller.viewAllNotifications,
                                child: Text(
                                  'Lihat Semua',
                                  style:
                                      AppText.pSmall(color: AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Obx(() {
                            if (controller.notifications.isEmpty) {
                              return Container(
                                padding: AppResponsive.padding(all: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Remix.notification_off_line,
                                      size: 48,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tidak ada notifikasi hari ini',
                                      style: AppText.p(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Column(
                              children: controller.notifications
                                  .take(3)
                                  .map((notification) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _buildNotificationCard(
                                    title: notification['title'],
                                    description: notification['body'],
                                    icon: _getRemixIcon(notification['icon']),
                                    color: _getNotificationColor(
                                        notification['color']),
                                    isRead: notification['is_read'],
                                  ),
                                );
                              }).toList(),
                            );
                          }),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
      bottomNavigationBar: AdminBottomNavigationBarView(),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: AppResponsive.padding(all: 3),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const Spacer(),
              Icon(
                Remix.more_2_fill,
                color: Colors.grey[400],
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppText.h5(),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppText.pSmall(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    bool isRead = false,
  }) {
    return Container(
      padding: AppResponsive.padding(all: 3),
      decoration: BoxDecoration(
        color: isRead ? Colors.grey[50] : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: isRead
            ? null
            : Border.all(
                color: color.withOpacity(0.2),
                width: 1,
              ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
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
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppText.h6(
                          color: isRead ? Colors.grey[600] : null,
                        ),
                      ),
                    ),
                    if (!isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppText.pSmall(
                    color: isRead ? Colors.grey[500] : Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Remix.arrow_right_s_line,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getRemixIcon(String iconName) {
    switch (iconName) {
      case 'basket':
        return Remix.shopping_basket_2_line;
      case 'syringe':
        return Remix.syringe_line;
      case 'medicine':
        return Remix.medicine_bottle_line;
      case 'calendar':
        return Remix.calendar_event_line;
      case 'warning':
        return Remix.error_warning_line;
      case 'info':
        return Remix.information_line;
      default:
        return Remix.notification_3_line;
    }
  }

  Color _getNotificationColor(String colorName) {
    switch (colorName) {
      case 'warning':
        return AppColors.warning;
      case 'secondary':
        return AppColors.secondary;
      case 'info':
        return AppColors.info;
      case 'success':
        return AppColors.success;
      case 'danger':
        return AppColors.danger;
      default:
        return AppColors.primary;
    }
  }
}
