import 'package:biovue/core/common/widgets/app_drawer_components.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/controllers/user_menubar_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UserMenuBar extends StatelessWidget {
  const UserMenuBar({
    super.key,
    this.selectedIndex = 0,
    this.onItemTap,
    this.onSignOut,
    this.logoAssetPath = 'assets/icons/logo.png',
  });

  final int selectedIndex;
  final ValueChanged<int>? onItemTap;
  final VoidCallback? onSignOut;
  final String logoAssetPath;

  Future<void> _handleSignOut(BuildContext context) async {
    Navigator.of(context).pop();
    await StorageService.logoutUser();
    onSignOut?.call();
    Get.offAllNamed(AppRoute.getLoginscreen());
  }

  String _resolveMemberLabel() {
    final String planName = (StorageService.planName ?? '').trim();
    if (planName.isNotEmpty) {
      return planName;
    }

    final String role = (StorageService.userType ?? '').trim();
    if (role.isNotEmpty) {
      return role;
    }
    return 'Member';
  }

  @override
  Widget build(BuildContext context) {
    const Color activeColor = AppColors.subscriptionTitle;
    final UserMenuBarController controller =
        Get.isRegistered<UserMenuBarController>()
            ? Get.find<UserMenuBarController>()
            : Get.put(UserMenuBarController());
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    planAccess.refreshIfNeeded();

    if (controller.selectedIndex.value != selectedIndex) {
      controller.setSelectedIndex(selectedIndex);
    }

    final List<_UserMenuItem> items = <_UserMenuItem>[
      const _UserMenuItem(
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
        feature: UserPlanFeature.dashboard,
      ),
      const _UserMenuItem(
        label: 'Projection',
        icon: Icons.show_chart_rounded,
        feature: UserPlanFeature.projection,
      ),
      const _UserMenuItem(
        label: 'Projection Gallery',
        icon: Icons.photo_library_outlined,
        feature: UserPlanFeature.projectionGallery,
      ),
      const _UserMenuItem(
        label: 'Assigned Programs',
        icon: Icons.assignment_outlined,
        feature: UserPlanFeature.assignedPrograms,
      ),
      const _UserMenuItem(
        label: 'Insights',
        icon: Icons.insights_outlined,
        feature: UserPlanFeature.insights,
      ),
      const _UserMenuItem(
        label: 'Habits',
        icon: Icons.monitor_heart_outlined,
        feature: UserPlanFeature.habits,
      ),
      const _UserMenuItem(
        label: 'Schedule & Reminders',
        icon: Icons.calendar_month_outlined,
        feature: UserPlanFeature.scheduleReminders,
      ),
      const _UserMenuItem(
        label: 'Support',
        icon: Icons.handshake_outlined,
        feature: UserPlanFeature.support,
      ),
      const _UserMenuItem(
        label: 'Message',
        icon: LucideIcons.messageCircle,
        feature: UserPlanFeature.message,
      ),
      const _UserMenuItem(
        label: 'Settings',
        icon: Icons.settings_outlined,
        feature: UserPlanFeature.settings,
      ),
    ];

    final String memberLabel = _resolveMemberLabel();

    return Drawer(
      width: 324,
      backgroundColor: const Color(0xFFF3F7FA),
      child: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF9FCFF), Color(0xFFF0F6F7)],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 5),
                child: AppDrawerHeaderCard(
                  title: memberLabel,
                  subtitle: 'Plan access snapshot',
                  logoAssetPath: logoAssetPath,
                  onClose: () => Navigator.of(context).pop(),
                  onUpgradeTap: () {
                    Navigator.of(context).pop();
                    Get.toNamed(AppRoute.getuserSubscriptionBilling());
                  },
                  statusChild: Obx(
                    () => AppDrawerStatusCard(
                      creditsLabel: planAccess.compactProjectionCreditsLabel,
                      creditsCount: planAccess.hasPlan
                          ? planAccess.projectionsRemaining.value
                          : 0,
                      expiryLabel: planAccess.compactExpiryCountdownLabel,
                      daysLeft: planAccess.cycleExpiresAt.value == null
                          ? null
                          : planAccess.cycleDaysLeft.value,
                      totalCycleDays: planAccess.effectiveCycleTotalDays > 0
                          ? planAccess.effectiveCycleTotalDays
                          : null,
                      isExpired: planAccess.isPlanExpired.value,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.uiBorder.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Obx(
                      () {
                        final int selected = controller.selectedIndex.value;
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 4),
                          itemBuilder: (context, index) {
                            final _UserMenuItem item = items[index];
                            final bool isActive = selected == index;
                            final bool isLocked =
                                planAccess.isFeatureLocked(item.feature);
                            return AppDrawerNavTile(
                              label: item.label,
                              icon: item.icon,
                              isActive: isActive,
                              isLocked: isLocked,
                              activeColor: activeColor,
                              onTap: () {
                                controller.setSelectedIndex(index);
                                Navigator.of(context).pop();
                                if (onItemTap != null) {
                                  onItemTap!(index);
                                  return;
                                }
                                controller.navigateToIndex(index);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.uiBorder.withValues(alpha: 0.78),
                    ),
                  ),
                  child: Column(
                    children: [
                      AppDrawerUtilityTile(
                        icon: Icons.description_outlined,
                        label: 'Terms & Condition',
                        onTap: () {
                          Navigator.of(context).pop();
                          Get.toNamed(AppRoute.getTermsAndConditions());
                        },
                      ),
                      Divider(
                        height: 1,
                        indent: 12,
                        endIndent: 12,
                        color: AppColors.uiBorder.withValues(alpha: 0.8),
                      ),
                      AppDrawerUtilityTile(
                        icon: Icons.quiz_outlined,
                        label: 'FAQ',
                        onTap: () {
                          Navigator.of(context).pop();
                          Get.toNamed(AppRoute.getFaq());
                        },
                      ),
                      Divider(
                        height: 1,
                        indent: 12,
                        endIndent: 12,
                        color: AppColors.uiBorder.withValues(alpha: 0.8),
                      ),
                      AppDrawerUtilityTile(
                        icon: Icons.logout_rounded,
                        label: 'Sign Out',
                        iconColor: const Color(0xFFB42318),
                        textColor: const Color(0xFFB42318),
                        onTap: () => _handleSignOut(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserMenuItem {
  const _UserMenuItem({
    required this.label,
    required this.icon,
    required this.feature,
  });

  final String label;
  final IconData icon;
  final UserPlanFeature feature;
}
