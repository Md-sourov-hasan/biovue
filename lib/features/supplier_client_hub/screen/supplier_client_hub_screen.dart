import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_drawer_data.dart';
import 'package:biovue/features/supplier_client_hub/controller/supplier_client_hub_controller.dart';
import 'package:biovue/features/supplier_client_hub/model/supplier_client_hub_model.dart';
import 'package:biovue/features/supplier_client_hub/widgets/supplier_client_hub_client_card.dart';
import 'package:biovue/features/supplier_client_hub/widgets/supplier_client_hub_search_section.dart';
import 'package:biovue/features/supplier_client_hub/widgets/supplier_client_hub_styles.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierClientHubScreen extends StatelessWidget {
  const SupplierClientHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SupplierClientHubController controller =
        Get.isRegistered<SupplierClientHubController>()
            ? Get.find<SupplierClientHubController>()
            : Get.put(SupplierClientHubController());

    return Scaffold(
      backgroundColor: SupplierClientHubStyles.background,
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showLogoBadge: false,
        titleText: 'Client Hub',
        subtitleText: 'Recommendations, matches, and outreach',
        showUserActions: true,
        hasNotification: false,
        onNotificationPressed: () =>
            Get.toNamed(AppRoute.getSupplierNotification()),
      ),
      drawer: GlobalAppDrawer(
        selectedIndex: 3,
        customItems: dashboardDrawerItems,
        onItemTap: _onDrawerItemTap,
      ),
      body: ProfessionalPlanFeatureGate(
        feature: ProfessionalPlanFeature.supplierClients,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double contentWidth =
                constraints.maxWidth > 700 ? 700 : constraints.maxWidth;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: Obx(
                  () => RefreshIndicator(
                    onRefresh: controller.refreshClients,
                    color: SupplierClientHubStyles.button,
                    child: ListView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                      children: [
                        SupplierClientHubSearchSection(
                          onChanged: controller.onSearchChanged,
                        ),
                        const SizedBox(height: 20),
                        if (controller.isLoading.value &&
                            controller.clients.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: SupplierClientHubStyles.button,
                              ),
                            ),
                          )
                        else if (controller.loadError.value.isNotEmpty &&
                            controller.clients.isEmpty)
                          _SupplierClientHubStateCard(
                            message: controller.loadError.value,
                            actionLabel: 'Retry',
                            onTap: () => controller.fetchClients(),
                          )
                        else if (controller.filteredClients.isEmpty)
                          const _SupplierClientHubEmptyState()
                        else
                          ...controller.filteredClients.map(
                            (SupplierClientHubItemModel item) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: SupplierClientHubClientCard(
                                item: item,
                                onFindMatch: () => controller.onFindMatch(item),
                              ),
                            ),
                          ),
                      ],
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

  void _onDrawerItemTap(int index) {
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
        Get.currentRoute != AppRoute.getAddNewProductScreenModuleRoute()) {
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
    }
  }
}

class _SupplierClientHubStateCard extends StatelessWidget {
  const _SupplierClientHubStateCard({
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
        color: SupplierClientHubStyles.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SupplierClientHubStyles.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: SupplierClientHubStyles.subtitle,
            ),
          ),
          if (actionLabel != null && onTap != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SupplierClientHubStyles.button,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: appMediumStyle(
                    fontSize: 13,
                    lineHeight: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SupplierClientHubEmptyState extends StatelessWidget {
  const _SupplierClientHubEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SupplierClientHubStyles.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SupplierClientHubStyles.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 28,
            color: SupplierClientHubStyles.muted,
          ),
          const SizedBox(height: 10),
          Text(
            'No recommendations found',
            style: appSemiBoldStyle(
              fontSize: 15,
              lineHeight: 18,
              color: SupplierClientHubStyles.title,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another search term or refresh to load more matches.',
            textAlign: TextAlign.center,
            style: appRegularStyle(
              fontSize: 12,
              lineHeight: 16,
              color: SupplierClientHubStyles.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}
