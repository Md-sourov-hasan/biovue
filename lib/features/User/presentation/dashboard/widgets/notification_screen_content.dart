import 'package:biovue/core/core.dart';
import 'package:biovue/features/User/controllers/dashboard/user_notification_controller.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_notification_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class NotificationScreenContent extends StatelessWidget {
  const NotificationScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UserNotificationController>()
        ? Get.find<UserNotificationController>()
        : Get.put(UserNotificationController());

    return Obx(() {
      if (controller.isLoading.value && controller.notifications.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final items = controller.showAllHistory.value
          ? controller.notifications
          : controller.notifications.take(6).toList();

      if (items.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.fetchNotifications,
          child: ListView(
            children: [
              const SizedBox(height: 200),
              Center(
                child: Text(
                  'No notifications found',
                  style: appMediumStyle(
                    fontSize: 16,
                    color: const Color(0xFF7A8089),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF2F2F2),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: controller.showAllHistory.value
                      ? controller.deleteAllNotifications
                      : null,
                  child: Text(
                    controller.showAllHistory.value ? 'Clear all' : 'Recent',
                    style: appMediumStyle(
                      fontSize: 34 / 2,
                      lineHeight: 22,
                      color: controller.showAllHistory.value
                          ? const Color(0xFFE53935)
                          : const Color(0xFF2D323A),
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: controller.markAllAsRead,
                  child: Text(
                    'Mark all as read',
                    style: appMediumStyle(
                      fontSize: 34 / 2,
                      lineHeight: 20,
                      color: AppColors.primarybutton,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.fetchNotifications,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E5E5),
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return InkWell(
                    onTap: () {
                      if (!item.isRead) {
                        controller.markSingleAsRead(item.id);
                      }
                    },
                    child: _NotificationTile(item: item),
                  );
                },
              ),
            ),
          ),
          if (controller.notifications.length > 6 &&
              !controller.showAllHistory.value)
            GestureDetector(
              onTap: controller.toggleShowAllHistory,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9E9E9),
                ),
                child: Text(
                  'View notification history',
                  style: appMediumStyle(
                    fontSize: 19 / 2 * 2,
                    lineHeight: 20,
                    color: const Color(0xFF0BA5A5),
                  ),
                ),
              ),
            ),
          SizedBox(height: 40.sp),
        ],
      );
    });
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final UserNotificationModel item;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserNotificationController>();
    return Container(
      decoration: BoxDecoration(
        color: item.isRead ? Colors.white : const Color(0xFFF7),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: item.iconBackgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, color: item.iconColor, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: appMediumStyle(
                          fontSize: 16,
                          lineHeight: 20,
                          color: const Color(0xFF2F343C),
                        ),
                      ),
                    ),
                    if (!item.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: const BoxDecoration(
                          color: AppColors.primarybutton,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.message,
                  style: appRegularStyle(
                    fontSize: 28 / 2,
                    lineHeight: 20,
                    color: const Color(0xFF7A8089),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.timeAgo,
                style: appSemiBoldStyle(
                  fontSize: 13,
                  lineHeight: 16,
                  color: const Color(0xFF2E333B),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFF7A8089),
                  size: 20,
                ),
                onPressed: () {
                  controller.deleteNotification(item.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
