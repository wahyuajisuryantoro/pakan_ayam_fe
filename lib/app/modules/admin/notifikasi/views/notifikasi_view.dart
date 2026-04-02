import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:remixicon/remixicon.dart';

import '../controllers/notifikasi_controller.dart';

class NotifikasiView extends GetView<NotifikasiController> {
  const NotifikasiView({super.key});
  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: AppColors.muted,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: controller.refreshNotifications,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (controller.notifications.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _buildNotificationList(),
              ),
            ],
          );
        }),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: Text(
        'Notifikasi',
        style: AppText.h5(color: AppColors.white),
      ),
      centerTitle: true,
      leading: IconButton(
          onPressed: Get.back,
          icon: Icon(
            Remix.arrow_left_s_line,
            color: AppColors.white,
          )),
      actions: [
        Obx(() => controller.notifications.isNotEmpty
            ? PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.white,
                ),
                onSelected: (value) {
                  if (value == 'mark_all_read') {
                    controller.markAllAsRead();
                  } else if (value == 'delete_all') {
                    controller.showDeleteAllConfirmation();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'mark_all_read',
                    child: Row(
                      children: [
                        Icon(Icons.mark_email_read, size: 20),
                        SizedBox(width: 8),
                        Text('Tandai Semua Dibaca'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete_all',
                    child: Row(
                      children: [
                        Icon(Icons.delete_sweep, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Hapus Semua',
                            style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              )
            : const SizedBox()),
      ],
    );
  }

  Widget _buildHeader() {
    return Obx(() {
      final unreadCount = controller.unreadCount.value;

      if (unreadCount == 0) return const SizedBox();

      return Container(
        width: double.infinity,
        padding: AppResponsive.padding(all: 4),
        margin: AppResponsive.margin(all: 4),
        decoration: BoxDecoration(
          color: AppColors.info.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.info.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: AppColors.info,
              size: AppResponsive.sp(16),
            ),
            SizedBox(width: AppResponsive.w(2)),
            Text(
              'Anda memiliki $unreadCount notifikasi yang belum dibaca',
              style: AppText.pSmall(color: AppColors.info),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildNotificationList() {
    return Obx(() => ListView.separated(
          padding: AppResponsive.padding(all: 4),
          itemCount: controller.notifications.length,
          separatorBuilder: (context, index) =>
              SizedBox(height: AppResponsive.h(1)),
          itemBuilder: (context, index) {
            final notification = controller.notifications[index];
            return _buildNotificationCard(notification);
          },
        ));
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final isUnread = notification['is_read'] == false;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnread
              ? AppColors.primary.withOpacity(0.3)
              : Colors.grey.withOpacity(0.2),
          width: isUnread ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (isUnread) {
            controller.markAsRead(notification['id']);
          }
        },
        child: Padding(
          padding: AppResponsive.padding(all: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNotificationHeader(notification),
              SizedBox(height: AppResponsive.h(1)),
              _buildNotificationContent(notification),
              SizedBox(height: AppResponsive.h(1.5)),
              _buildNotificationFooter(notification),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationHeader(Map<String, dynamic> notification) {
    final isUnread = notification['is_read'] == false;
    final type = notification['type'] ?? '';

    return Row(
      children: [
        Container(
          padding: AppResponsive.padding(all: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            controller.getNotificationIcon(type),
            color: AppColors.primary,
            size: AppResponsive.sp(20),
          ),
        ),
        SizedBox(width: AppResponsive.w(3)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.getNotificationTypeText(type),
                      style: AppText.pSmallBold(
                        color: isUnread ? AppColors.primary : AppColors.dark,
                      ),
                    ),
                  ),
                  if (isUnread)
                    Container(
                      width: AppResponsive.w(2),
                      height: AppResponsive.w(2),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              Text(
                controller.formatDateTime(notification['created_at']),
                style: AppText.small(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: AppResponsive.sp(18),
            color: Colors.grey[600],
          ),
          onSelected: (value) {
            if (value == 'mark_read' && isUnread) {
              controller.markAsRead(notification['id']);
            } else if (value == 'delete') {
              controller.showDeleteConfirmation(
                notification['id'],
                notification['title'],
              );
            }
          },
          itemBuilder: (context) => [
            if (isUnread)
              const PopupMenuItem(
                value: 'mark_read',
                child: Row(
                  children: [
                    Icon(Icons.mark_email_read, size: 18),
                    SizedBox(width: 8),
                    Text('Tandai Dibaca'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Hapus', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotificationContent(Map<String, dynamic> notification) {
    final isUnread = notification['is_read'] == false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          notification['title'] ?? '',
          style: AppText.h6(
            color: isUnread ? AppColors.dark : Colors.grey[700],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: AppResponsive.h(1)),
        Text(
          notification['body'] ?? '',
          style: AppText.pSmall(
            color: isUnread ? AppColors.dark : Colors.grey[600],
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildNotificationFooter(Map<String, dynamic> notification) {
    final isUnread = notification['is_read'] == false;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: AppResponsive.padding(horizontal: 3, vertical: 1),
          decoration: BoxDecoration(
            color: isUnread
                ? AppColors.primary.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            isUnread ? 'Belum Dibaca' : 'Sudah Dibaca',
            style: AppText.small(
              color: isUnread ? AppColors.primary : Colors.grey[600],
            ),
          ),
        ),
        if (isUnread)
          TextButton(
            onPressed: () => controller.markAsRead(notification['id']),
            child: Text(
              'Tandai Dibaca',
              style: AppText.pSmall(color: AppColors.primary),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: AppResponsive.sp(80),
            color: Colors.grey[400],
          ),
          SizedBox(height: AppResponsive.h(2)),
          Text(
            'Belum Ada Notifikasi',
            style: AppText.h5(color: Colors.grey[600]),
          ),
          SizedBox(height: AppResponsive.h(1)),
          Text(
            'Notifikasi akan muncul di sini ketika Anda menerima penugasan baru',
            style: AppText.pSmall(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppResponsive.h(3)),
          ElevatedButton.icon(
            onPressed: controller.refreshNotifications,
            icon: const Icon(Icons.refresh),
            label: const Text('Muat Ulang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: AppResponsive.padding(horizontal: 6, vertical: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
