import 'package:biovue/core/common/widgets/current_user_avatar.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/controllers/dashboard/user_notification_controller.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardHeaderBar extends StatelessWidget {
  const DashboardHeaderBar({
    super.key,
    required this.title,
    required this.onMenuTap,
    required this.onNotificationTap,
    this.profileImagePath,
  });

  final String title;
  final String? profileImagePath;
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DashboardScreenVariables.headerBackgroundColor,
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            _HeaderActionButton(
              icon: Icons.menu_rounded,
              onTap: onMenuTap,
            ),
            const Spacer(),
            Text(
              title,
              style: appBoldStyle(
                fontSize: 16,
                lineHeight: 20,
                color: DashboardScreenVariables.titleColor,
              ),
            ),
            const Spacer(),
            _HeaderActionButton(
              icon: Icons.notifications_none_rounded,
              onTap: onNotificationTap,
              showUnreadIndicator: true,
            ),
            const SizedBox(width: 8),
            CurrentUserAvatar(
              radius: 17,
              fallbackAssetPath: profileImagePath,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.onTap,
    this.showUnreadIndicator = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showUnreadIndicator;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                icon,
                color: DashboardScreenVariables.subtitleColor,
                size: 20,
              ),
            ),
          ),
        ),
        if (showUnreadIndicator)
          Obx(() {
            final bool hasUnread =
                Get.isRegistered<UserNotificationController>() &&
                    Get.find<UserNotificationController>()
                        .hasUnreadNotifications;
            if (!hasUnread) {
              return const SizedBox.shrink();
            }
            return Positioned(
              right: 4,
              top: 4,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            );
          }),
      ],
    );
  }
}
