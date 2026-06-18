import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:biovue/features/dashboard_screen/controller/dashboard_screen_controller.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_data.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_drawer_data.dart';
import 'package:biovue/features/dashboard_screen/widgets/dashboard_stats_section.dart';
import 'package:biovue/features/dashboard_screen/widgets/recent_products_section.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardScreenController controller =
        Get.isRegistered<DashboardScreenController>()
            ? Get.find<DashboardScreenController>()
            : Get.put(DashboardScreenController());

    return Scaffold(
      backgroundColor: DashboardScreenVariables.backgroundColor,
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showLogoBadge: false,
        titleText: 'Supplier Dashboard',
        subtitleText: 'Overview, activity, and store health',
        showUserActions: true,
        hasNotification: false,
        onNotificationPressed: () =>
            Get.toNamed(AppRoute.getSupplierNotification()),
      ),
      drawer: GlobalAppDrawer(
        selectedIndex: 0,
        customItems: dashboardDrawerItems,
        onItemTap: (index) {
          if (index == 0 &&
              Get.currentRoute != AppRoute.getDashboardScreenModuleRoute()) {
            Get.toNamed(AppRoute.getDashboardScreenModuleRoute());
            return;
          }
          if (index == 1 &&
              Get.currentRoute != AppRoute.getMyProductScreenModuleRoute()) {
            Get.toNamed(AppRoute.getMyProductScreenModuleRoute());
            return;
          }
          if (index == 2 &&
              Get.currentRoute !=
                  AppRoute.getAddNewProductScreenModuleRoute()) {
            Get.toNamed(AppRoute.getAddNewProductScreenModuleRoute());
            return;
          }
          if (index == 3 &&
              Get.currentRoute != AppRoute.getSupplierClientHubRoute()) {
            Get.toNamed(AppRoute.getSupplierClientHubRoute());
            return;
          }
          if (index == 4 && Get.currentRoute != AppRoute.getProfileSetting()) {
            Get.toNamed(AppRoute.getProfileSetting());
            return;
          }
        },
      ),
      body: ProfessionalPlanFeatureGate(
        feature: ProfessionalPlanFeature.supplierDashboard,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double contentWidth =
                constraints.maxWidth > DashboardScreenVariables.maxContentWidth
                    ? DashboardScreenVariables.maxContentWidth
                    : constraints.maxWidth;
            final double horizontalPadding =
                constraints.maxWidth >= 700 ? 18.0 : 12.0;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: Obx(
                  () => RefreshIndicator(
                    onRefresh: () => controller.fetchDashboardData(
                      showLoader: false,
                    ),
                    color: DashboardScreenVariables.accentColor,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        14,
                        horizontalPadding,
                        20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _DashboardIntroCard(),
                          const SizedBox(height: 18),
                          if (controller.isLoading.value &&
                              controller.stats.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 80),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: DashboardScreenVariables.accentColor,
                                ),
                              ),
                            )
                          else if (controller.loadError.value.isNotEmpty &&
                              controller.stats.isEmpty)
                            _DashboardStateCard(
                              message: controller.loadError.value,
                              actionLabel: 'Retry',
                              onTap: () => controller.fetchDashboardData(),
                            )
                          else ...[
                            DashboardStatsSection(
                              upperStats: controller.upperStats,
                              lowerStat: controller.lowerStat,
                            ),
                            const SizedBox(height: 18),
                            RecentProductsSection(
                              products: controller.recentProducts,
                              onViewAllTap: () => Get.toNamed(
                                AppRoute.getMyProductScreenModuleRoute(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardIntroCard extends StatelessWidget {
  const _DashboardIntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF2FBFA),
            Color(0xFFFFFFFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: DashboardScreenVariables.cardBorderColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: DashboardScreenVariables.accentColor.withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.dashboard_customize_outlined,
              color: DashboardScreenVariables.accentColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DashboardScreenVariables.dashboardTitle,
                  style: appBoldStyle(
                    fontSize: 20,
                    lineHeight: 24,
                    color: DashboardScreenVariables.titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Monitor product performance, manage stock updates, and track recent activity in one place.',
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 18,
                    color: DashboardScreenVariables.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardStateCard extends StatelessWidget {
  const _DashboardStateCard({
    required this.message,
    this.actionLabel,
    this.onTap,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardScreenVariables.cardBorderColor),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: DashboardScreenVariables.subtitleColor,
            ),
          ),
          if (actionLabel != null && onTap != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: DashboardScreenVariables.accentColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
