import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/controllers/dashboard/user_notification_controller.dart';
import 'package:biovue/features/supplier_client_hub/widgets/supplier_client_hub_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierClientHubHeader extends StatelessWidget {
  const SupplierClientHubHeader({
    super.key,
    required this.onMenuTap,
    required this.onNotificationTap,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SupplierClientHubStyles.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(
            children: [
              _HeaderIconButton(
                icon: Icons.menu_rounded,
                onTap: onMenuTap,
              ),
              Expanded(
                child: Text(
                  'Clients',
                  textAlign: TextAlign.center,
                  style: appBoldStyle(
                    fontSize: 16,
                    lineHeight: 20,
                    color: SupplierClientHubStyles.title,
                  ),
                ),
              ),
              _HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                onTap: onNotificationTap,
                showUnreadIndicator: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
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
              width: 36,
              height: 36,
              child: Icon(
                icon,
                size: 22,
                color: SupplierClientHubStyles.title,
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
              right: 2,
              top: 2,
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
