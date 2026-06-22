import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:biovue/core/common/widgets/app_drawer_components.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class GlobalAppDrawer extends StatelessWidget {
  final int selectedIndex;
  final VoidCallback? onSignOut;
  final List<GlobalDrawerItem>? customItems;
  final ValueChanged<int>? onItemTap;
  final double drawerWidth;
  final double drawerHeightFactor;
  final double logoHeight;
  final double signOutBottomPadding;
  final double outerBottomGap;
  final String? memberLabel;
  final String logoAssetPath;
  final bool? showStatusCard;
  final String? statusCreditsLabel;
  final int? statusCreditsCount;
  final String? statusExpiryLabel;
  final int? statusDaysLeft;
  final int? statusCycleTotalDays;
  final bool? statusExpired;

  const GlobalAppDrawer({
    super.key,
    this.selectedIndex = 0,
    this.onSignOut,
    this.customItems,
    this.onItemTap,
    this.drawerWidth = 320,
    this.drawerHeightFactor = 1.0,
    this.logoHeight = 30,
    this.signOutBottomPadding = 14,
    this.outerBottomGap = 0,
    this.memberLabel,
    this.logoAssetPath = 'assets/icons/logo.png',
    this.showStatusCard,
    this.statusCreditsLabel,
    this.statusCreditsCount,
    this.statusExpiryLabel,
    this.statusDaysLeft,
    this.statusCycleTotalDays,
    this.statusExpired,
  });

  Future<void> _handleSignOut(
    BuildContext context,
    _GlobalAppDrawerController controller,
  ) async {
    Navigator.of(context).pop();
    await StorageService.logoutUser();
    onSignOut?.call();
    controller.setSelectedIndex(0);
    Get.offAllNamed(AppRoute.getRoleselection());
  }

  String _resolveMemberLabel({required bool hasSession}) {
    final String overrideLabel = (memberLabel ?? '').trim();
    if (overrideLabel.isNotEmpty) {
      return overrideLabel;
    }
    if (!hasSession) {
      return 'Quick Menu';
    }

    final List<String?> candidates = <String?>[
      StorageService.planName,
      StorageService.professionType,
      StorageService.userType,
      StorageService.role,
    ];

    for (final String? raw in candidates) {
      final String value = (raw ?? '').trim();
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return _humanizeLabel(value);
      }
    }

    return 'Member';
  }

  String _humanizeLabel(String value) {
    return value
        .split(RegExp(r'[_\s]+'))
        .where((String part) => part.trim().isNotEmpty)
        .map(
          (String part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  bool _isProfessionalAccount() {
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    return profession == 'trainer_coach' ||
        profession == 'nutritionist' ||
        profession == 'supplement_supplier';
  }

  _GlobalDrawerStatusSnapshot _resolveStatusSnapshot(
    ProfessionalPlanAccessController? professionalAccess,
  ) {
    final bool hasExplicitStatus = statusCreditsLabel != null ||
        statusCreditsCount != null ||
        statusExpiryLabel != null ||
        statusDaysLeft != null ||
        statusCycleTotalDays != null ||
        statusExpired != null;

    if (hasExplicitStatus) {
      final bool explicitExpired = statusExpired ?? false;
      final int? explicitDaysLeft = explicitExpired ? 0 : statusDaysLeft;
      final String expiryLabel = (statusExpiryLabel ?? '').trim().isNotEmpty
          ? statusExpiryLabel!.trim()
          : _buildExpiryLabel(
              daysLeft: explicitDaysLeft,
              isExpired: explicitExpired,
            );

      return _GlobalDrawerStatusSnapshot(
        creditsLabel: (statusCreditsLabel ?? '--').trim(),
        creditsCount: statusCreditsCount,
        expiryLabel: expiryLabel,
        daysLeft: explicitDaysLeft,
        totalCycleDays: statusCycleTotalDays,
        isExpired: explicitExpired,
      );
    }

    if (professionalAccess != null) {
      return _GlobalDrawerStatusSnapshot(
        creditsLabel: professionalAccess.compactProjectionCreditsLabel,
        creditsCount: professionalAccess.statusCreditsCount,
        expiryLabel: professionalAccess.compactExpiryCountdownLabel,
        daysLeft: professionalAccess.cycleExpiresAt.value == null
            ? null
            : professionalAccess.cycleDaysLeft.value,
        totalCycleDays: professionalAccess.effectiveCycleTotalDays > 0
            ? professionalAccess.effectiveCycleTotalDays
            : null,
        isExpired: professionalAccess.isPlanExpired.value,
      );
    }

    final int storedCycleDays = StorageService.planDuration;
    final DateTime? activatedAt = StorageService.planActivatedAt;
    if (storedCycleDays <= 0 || activatedAt == null) {
      return const _GlobalDrawerStatusSnapshot(
        creditsLabel: '--',
        creditsCount: null,
        expiryLabel: '--',
        daysLeft: null,
        totalCycleDays: null,
        isExpired: false,
      );
    }

    final DateTime expiresAt = activatedAt.add(Duration(days: storedCycleDays));
    final bool hasExpired = !DateTime.now().isBefore(expiresAt);
    final int daysLeft = hasExpired ? 0 : _calculateDaysLeft(expiresAt);

    return _GlobalDrawerStatusSnapshot(
      creditsLabel: '--',
      creditsCount: null,
      expiryLabel: _buildExpiryLabel(
        daysLeft: daysLeft,
        isExpired: hasExpired,
      ),
      daysLeft: daysLeft,
      totalCycleDays: storedCycleDays,
      isExpired: hasExpired,
    );
  }

  int _calculateDaysLeft(DateTime expiresAt) {
    final Duration diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) {
      return 0;
    }
    return (diff.inMinutes / (60 * 24)).ceil().clamp(0, 9999);
  }

  String _buildExpiryLabel({
    required int? daysLeft,
    required bool isExpired,
  }) {
    if (isExpired) {
      return 'EXPIRED';
    }
    if (daysLeft == null) {
      return '--';
    }
    if (daysLeft <= 0) {
      return 'TODAY';
    }
    if (daysLeft == 1) {
      return '1 DAY';
    }
    return '$daysLeft DAYS';
  }

  @override
  Widget build(BuildContext context) {
    const activeColor = AppColors.subscriptionTitle;
    final bool hasSession = StorageService.hasToken();
    final bool isProfessionalAccount = _isProfessionalAccount();
    final ProfessionalPlanAccessController? professionalAccess =
        isProfessionalAccount
            ? ProfessionalPlanAccessController.ensureRegistered()
            : null;
    professionalAccess?.refreshIfNeeded();
    final bool shouldShowStatus = showStatusCard ??
        hasSession ||
            statusCreditsLabel != null ||
            statusCreditsCount != null ||
            statusExpiryLabel != null ||
            statusDaysLeft != null ||
            statusCycleTotalDays != null ||
            statusExpired != null;
    final String resolvedMemberLabel =
        _resolveMemberLabel(hasSession: hasSession);
    final controller = Get.isRegistered<_GlobalAppDrawerController>()
        ? Get.find<_GlobalAppDrawerController>()
        : Get.put(_GlobalAppDrawerController());

    final items = customItems ??
        <GlobalDrawerItem>[
          GlobalDrawerItem(
            label: "Overview",
            icon: Icons.bar_chart_outlined,
            route: AppRoute.overview,
            professionalFeature: ProfessionalPlanFeature.trainerDashboard,
          ),
          GlobalDrawerItem(
            label: "Clients",
            icon: Icons.groups_outlined,
            route: AppRoute.viewAllClients,
            professionalFeature: ProfessionalPlanFeature.trainerClients,
          ),
          GlobalDrawerItem(
            label: "Programs",
            icon: Icons.menu_book_outlined,
            route: AppRoute.programs,
            professionalFeature: ProfessionalPlanFeature.trainerPrograms,
          ),
          GlobalDrawerItem(
            label: "Messages",
            icon: LucideIcons.messageSquare,
            route: AppRoute.massages,
            professionalFeature: ProfessionalPlanFeature.trainerMessages,
          ),
          GlobalDrawerItem(
            label: "Calendar",
            icon: Icons.calendar_today_outlined,
            route: AppRoute.calenders,
            professionalFeature: ProfessionalPlanFeature.trainerCalendar,
          ),
          GlobalDrawerItem(
            label: "Settings",
            icon: Icons.settings_outlined,
            route: AppRoute.settings,
            professionalFeature: ProfessionalPlanFeature.settings,
          ),
        ];

    final routeIndex =
        customItems == null ? _indexFromRoute(Get.currentRoute) : null;
    var resolvedIndex = routeIndex ?? selectedIndex;
    if (resolvedIndex < 0 || resolvedIndex >= items.length) {
      resolvedIndex = 0;
    }
    if (controller.selectedIndex.value != resolvedIndex) {
      controller.setSelectedIndex(resolvedIndex);
    }
    final normalizedHeightFactor =
        drawerHeightFactor.clamp(0.5, 1.0).toDouble();

    return Padding(
      padding: EdgeInsets.only(bottom: outerBottomGap),
      child: Drawer(
        width: drawerWidth,
        backgroundColor: const Color(0xFFF3F7FA),
        child: SafeArea(
          child: Obx(() {
            final _GlobalDrawerStatusSnapshot statusSnapshot =
                _resolveStatusSnapshot(professionalAccess);
            final int selected = controller.selectedIndex.value;

            return FractionallySizedBox(
              heightFactor: normalizedHeightFactor,
              alignment: Alignment.topCenter,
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
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                      child: AppDrawerHeaderCard(
                        title: resolvedMemberLabel,
                        subtitle: shouldShowStatus
                            ? 'Plan access snapshot'
                            : 'Quick navigation',
                        logoAssetPath: logoAssetPath,
                        logoSize: logoHeight,
                        onClose: () => Navigator.of(context).pop(),
                        onUpgradeTap: () {
                          Navigator.of(context).pop();
                          final String profession =
                              (StorageService.professionType ?? '')
                                  .trim()
                                  .toLowerCase();
                          final bool isSupplier =
                              profession == 'supplement_supplier';
                          final String targetRoute = isSupplier
                              ? AppRoute.getSupplierSubscriptionBilling()
                              : AppRoute.getTrainerSubscriptionBilling();
                          Get.toNamed(targetRoute);
                        },
                        statusChild: shouldShowStatus
                            ? AppDrawerStatusCard(
                                creditsLabel: statusSnapshot.creditsLabel,
                                creditsCount: statusSnapshot.creditsCount,
                                expiryLabel: statusSnapshot.expiryLabel,
                                daysLeft: statusSnapshot.daysLeft,
                                totalCycleDays: statusSnapshot.totalCycleDays,
                                isExpired: statusSnapshot.isExpired,
                              )
                            : null,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.uiBorder.withValues(alpha: 0.75),
                            ),
                          ),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final bool isActive = selected == index;
                              final bool isLocked =
                                  professionalAccess != null &&
                                      item.professionalFeature != null &&
                                      professionalAccess.isFeatureLocked(
                                        item.professionalFeature!,
                                      );
                              return AppDrawerNavTile(
                                label: item.label,
                                icon: item.icon,
                                isActive: isActive,
                                isLocked: isLocked,
                                activeColor: activeColor,
                                onTap: () {
                                  controller.setSelectedIndex(index);
                                  Navigator.of(context).pop();
                                  onItemTap?.call(index);
                                  if (onItemTap != null) return;
                                  if (item.onTap != null) {
                                    item.onTap!.call();
                                    return;
                                  }
                                  if (item.route != null &&
                                      Get.currentRoute != item.route) {
                                    Get.toNamed(item.route!);
                                  }
                                },
                              );
                            },
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 4),
                            itemCount: items.length,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        12,
                        0,
                        12,
                        signOutBottomPadding,
                      ),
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
                              onTap: () => _handleSignOut(context, controller),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  int? _indexFromRoute(String route) {
    if (route == AppRoute.overview || route == AppRoute.recommendedClients) {
      return 0;
    }
    if (route == AppRoute.clients ||
        route == AppRoute.viewAllClients ||
        route == AppRoute.indivualClient ||
        route == AppRoute.needAttentionClient ||
        route == AppRoute.activityTrends ||
        route == AppRoute.nutritionOverview ||
        route == AppRoute.weightProgress ||
        route == AppRoute.sleepPatterns) {
      return 1;
    }
    if (route == AppRoute.programs) return 2;
    if (route == AppRoute.massages) return 3;
    if (route == AppRoute.calenders) return 4;
    if (route == AppRoute.settings) return 5;
    return null;
  }
}

class _GlobalDrawerStatusSnapshot {
  const _GlobalDrawerStatusSnapshot({
    required this.creditsLabel,
    required this.creditsCount,
    required this.expiryLabel,
    required this.daysLeft,
    required this.totalCycleDays,
    required this.isExpired,
  });

  final String creditsLabel;
  final int? creditsCount;
  final String expiryLabel;
  final int? daysLeft;
  final int? totalCycleDays;
  final bool isExpired;
}

class GlobalDrawerItem {
  final String label;
  final IconData icon;
  final String? route;
  final VoidCallback? onTap;
  final ProfessionalPlanFeature? professionalFeature;

  const GlobalDrawerItem({
    required this.label,
    required this.icon,
    this.route,
    this.onTap,
    this.professionalFeature,
  });
}

class _GlobalAppDrawerController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  void setSelectedIndex(int index) {
    selectedIndex.value = index;
  }
}
