import 'package:biovue/core/common/widgets/current_user_avatar.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/features/User/controllers/dashboard/user_notification_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'package:sizer/sizer.dart';

enum AppBarNotificationDestination {
  none,
  user,
  trainer,
}

class GlobalAppBar extends StatelessWidget implements PreferredSizeWidget {
  // Navigation & Identity
  final VoidCallback? onMenuPressed;
  final bool showMenuIcon;
  final IconData? leadingIcon;
  final VoidCallback? onLeadingPressed;
  final bool showLogoBadge;
  final String? titleText;
  final String? subtitleText;

  // Action Button (For "Sign In", "Get Started", "Back to Home")
  final String? actionButtonText;
  final VoidCallback? onActionButtonPressed;
  final bool showSignInText;
  final VoidCallback? onSignInPressed;

  // Profile & Notifications
  final bool showUserActions; // Toggle for Notification/Avatar
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;
  final String? profileImageUrl;
  final bool hasNotification;
  final AppBarNotificationDestination notificationDestination;

  const GlobalAppBar({
    super.key,
    this.onMenuPressed,
    this.showMenuIcon = true,
    this.leadingIcon,
    this.onLeadingPressed,
    this.showLogoBadge = true,
    this.titleText,
    this.subtitleText,
    this.actionButtonText,
    this.onActionButtonPressed,
    this.showSignInText = false,
    this.onSignInPressed,
    this.showUserActions = false,
    this.onNotificationPressed,
    this.onProfilePressed,
    this.profileImageUrl,
    this.hasNotification = false,
    this.notificationDestination = AppBarNotificationDestination.none,
  });

  @override
  Widget build(BuildContext context) {
    final VoidCallback notificationHandler =
        onNotificationPressed ?? _defaultNotificationAction() ?? () {};
    final profileHandler = onProfilePressed ?? _defaultProfileAction();
    final bool showLeadingButton = leadingIcon != null || showMenuIcon;

    return AppBar(
      backgroundColor: const Color(0xFFF3F7FA),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      toolbarHeight: 74,
      title: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 7.sp),
        margin: EdgeInsets.symmetric(horizontal: 10.sp),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF2F8F9)],
          ),
          borderRadius: BorderRadius.circular(18.sp),
          border: Border.all(
            color: const Color(0xFFD8E4EE),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x140F172A),
              blurRadius: 16.sp,
              offset: Offset(0, 4.sp),
            ),
          ],
        ),
        child: Row(
          children: [
            if (showLeadingButton) ...[
              _buildLeadingButton(context),
              SizedBox(width: 10.sp),
            ],
            Expanded(
              child: _buildIdentitySection(),
            ),
            if (showSignInText)
              Padding(
                padding: EdgeInsets.only(right: 6.sp),
                child: TextButton(
                  onPressed: onSignInPressed,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF263238),
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                  ),
                  child: const Text(
                    "Sign In",
                    style: TextStyle(
                      color: Color(0xFF263238),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (actionButtonText != null)
              Padding(
                padding: EdgeInsets.only(left: 6.sp),
                child: _buildManualActionButton(
                  text: actionButtonText!,
                  onTap: onActionButtonPressed ?? () {},
                ),
              ),
            if (showUserActions) ...[
              if (_isTrainerAccount()) ...[
                SizedBox(width: 6.sp),
                _buildMembersBadge(),
              ],
              SizedBox(width: 6.sp),
              Stack(
                alignment: Alignment.center,
                children: [
                  _buildChromeIconButton(
                    icon: Iconsax.notification,
                    onTap: notificationHandler,
                  ),
                  Obx(() {
                    bool shouldShow = hasNotification;
                    if (Get.isRegistered<UserNotificationController>()) {
                      shouldShow = Get.find<UserNotificationController>()
                          .hasUnreadNotifications;
                    }
                    if (!shouldShow) return const SizedBox.shrink();
                    return Positioned(
                      right: 1.sp,
                      top: 1.sp,
                      child: Container(
                        height: 10.sp,
                        width: 10.sp,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE00018),
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 1.6.sp),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              SizedBox(width: 6.sp),
              GestureDetector(
                onTap: profileHandler,
                child: Container(
                  padding: EdgeInsets.all(1.4.sp),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF18A0A8), Color(0xFF0E7D84)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x2218A0A8),
                        blurRadius: 10.sp,
                        offset: Offset(0, 3.sp),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(1.sp),
                    child: CurrentUserAvatar(
                      radius: 15.sp,
                      fallbackAssetPath: profileImageUrl,
                      iconColor: Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 18);

  Widget _buildLeadingButton(BuildContext context) {
    return Builder(
      builder: (BuildContext buttonContext) => _buildChromeIconButton(
        icon: leadingIcon ?? Icons.menu_rounded,
        onTap: onLeadingPressed ??
            onMenuPressed ??
            () => Scaffold.of(buttonContext).openDrawer(),
      ),
    );
  }

  Widget _buildIdentitySection() {
    final String resolvedTitle = (titleText ?? '').trim();
    final String resolvedSubtitle = (subtitleText ?? '').trim();
    final bool hasTextIdentity =
        resolvedTitle.isNotEmpty || resolvedSubtitle.isNotEmpty;

    if (!hasTextIdentity) {
      if (!showLogoBadge) {
        return const SizedBox.shrink();
      }
      return Align(
        alignment: Alignment.centerLeft,
        child: _buildLogoBadge(),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogoBadge) ...[
          _buildLogoBadge(),
          SizedBox(width: 10.sp),
        ],
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (resolvedTitle.isNotEmpty)
                Text(
                  resolvedTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2D2E),
                    height: 1.08,
                  ),
                ),
              if (resolvedSubtitle.isNotEmpty) ...[
                SizedBox(height: resolvedTitle.isNotEmpty ? 2.sp : 0),
                Text(
                  resolvedSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF7A8793),
                    height: 1.15,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  VoidCallback? _defaultNotificationAction() {
    switch (notificationDestination) {
      case AppBarNotificationDestination.user:
        return _notificationToggleAction(AppRoute.getUserNotification());
      case AppBarNotificationDestination.trainer:
        return _notificationToggleAction(AppRoute.getTrainerNotification());
      case AppBarNotificationDestination.none:
        final String normalizedProfession =
            (StorageService.professionType ?? '').trim().toLowerCase();

        final String inferredDestination = switch (normalizedProfession) {
          'trainer_coach' ||
          'nutritionist' =>
            AppRoute.getTrainerNotification(),
          'supplement_supplier' => AppRoute.getSupplierNotification(),
          _ => AppRoute.getUserNotification(),
        };

        return _notificationToggleAction(inferredDestination);
    }
  }

  VoidCallback _notificationToggleAction(String targetRoute) {
    return () {
      if (Get.currentRoute == targetRoute) {
        final bool canPop = Get.key.currentState?.canPop() ?? false;
        if (canPop) {
          Get.back();
        }
        return;
      }
      Get.toNamed(targetRoute);
    };
  }

  VoidCallback _defaultProfileAction() {
    final String normalizedProfession =
        (StorageService.professionType ?? '').trim().toLowerCase();

    final String destination = switch (normalizedProfession) {
      'trainer_coach' || 'nutritionist' => AppRoute.getsettings(),
      'supplement_supplier' => AppRoute.getProfileSetting(),
      _ => AppRoute.getUserProfileInformation(),
    };

    return () {
      if (Get.currentRoute != destination) {
        Get.toNamed(destination);
      }
    };
  }

  bool _isProfessionalAccount() {
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    return profession == 'trainer_coach' ||
        profession == 'nutritionist' ||
        profession == 'supplement_supplier';
  }

  bool _isTrainerAccount() {
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    return profession == 'trainer_coach' ||
        profession == 'nutritionist';
  }

  Widget _buildMembersBadge() {
    final ProfessionalPlanAccessController controller =
        ProfessionalPlanAccessController.ensureRegistered();
    return Obx(() {
      final int count = controller.memberLimit.value;
      final bool isRed = count <= 3;
      final Color bgColor = isRed ? const Color(0xFFE00018) : const Color(0xFF1B72E8);

      return Container(
        height: 38.sp,
        padding: EdgeInsets.symmetric(horizontal: 10.sp),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14.sp),
          border: Border.all(
            color: const Color(0xFFD8E4EE),
          ),
          boxShadow: [
            BoxShadow(
              color: bgColor.withValues(alpha: 0.15),
              blurRadius: 10.sp,
              offset: Offset(0, 3.sp),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.people_alt_rounded,
              color: Colors.white,
              size: 16.sp,
            ),
            SizedBox(width: 6.sp),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "MEMBERS",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 8.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    height: 1.1,
                  ),
                ),
                Text(
                  "$count",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

Widget _buildChromeIconButton({
  required IconData icon,
  required VoidCallback onTap,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(14.sp),
    onTap: onTap,
    child: Container(
      width: 36.sp,
      height: 36.sp,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7F8),
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(
          color: const Color(0xFFD8E4EE),
        ),
      ),
      child: Icon(
        icon,
        color: const Color(0xFF1F2D2E),
        size: 20.sp,
      ),
    ),
  );
}

Widget _buildLogoBadge() {
  return Container(
    height: 38.sp,
    padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF5F4),
      borderRadius: BorderRadius.circular(14.sp),
      border: Border.all(
        color: const Color(0xFFD8E4EE),
      ),
    ),
    child: Image.asset(
      "assets/icons/logo.png",
      height: 24.sp,
      fit: BoxFit.contain,
    ),
  );
}

Widget _buildManualActionButton({
  required String text,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 7.sp),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF18A0A8), Color(0xFF0F7C84)],
        ),
        borderRadius: BorderRadius.circular(30.sp),
        boxShadow: [
          BoxShadow(
            color: const Color(0x2218A0A8),
            blurRadius: 8.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8.sp),
          // The white circular arrow icon
          Container(
            padding: EdgeInsets.all(4.sp),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.north_east,
              size: 14,
              color: Color(0xFF14949C),
            ),
          ),
        ],
      ),
    ),
  );
}
