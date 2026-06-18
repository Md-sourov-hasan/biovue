import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:biovue/features/My_product_screen/controller/my_product_screen_controller.dart';
import 'package:biovue/features/My_product_screen/data/my_product_data.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_drawer_data.dart';
import 'package:biovue/features/My_product_screen/widgets/my_product_card.dart';
import 'package:biovue/features/My_product_screen/widgets/my_product_filter_add_row.dart';
import 'package:biovue/features/My_product_screen/widgets/my_product_search_bar.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyProductScreen extends StatelessWidget {
  const MyProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MyProductScreenController controller =
        Get.isRegistered<MyProductScreenController>()
            ? Get.find<MyProductScreenController>()
            : Get.put(MyProductScreenController());

    return Scaffold(
      backgroundColor: MyProductScreenVariables.backgroundColor,
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showLogoBadge: false,
        titleText: MyProductScreenVariables.title,
        subtitleText: 'Browse, edit, and publish store products',
        showUserActions: true,
        hasNotification: false,
        onNotificationPressed: () =>
            Get.toNamed(AppRoute.getSupplierNotification()),
      ),
      drawer: GlobalAppDrawer(
        selectedIndex: 1,
        customItems: dashboardDrawerItems,
        onItemTap: _onDrawerItemTap,
      ),
      body: ProfessionalPlanFeatureGate(
        feature: ProfessionalPlanFeature.supplierProducts,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double contentWidth =
                constraints.maxWidth > MyProductScreenVariables.maxContentWidth
                    ? MyProductScreenVariables.maxContentWidth
                    : constraints.maxWidth;
            final double horizontalPadding =
                constraints.maxWidth >= 700 ? 14.0 : 10.0;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: Obx(
                  () => RefreshIndicator(
                    onRefresh: () =>
                        controller.fetchProducts(showLoader: false),
                    color: MyProductScreenVariables.addButtonColor,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        10,
                        horizontalPadding,
                        12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          MyProductSearchBar(
                            onChanged: controller.onSearchChanged,
                          ),
                          const SizedBox(height: 12),
                          MyProductFilterAddRow(
                            selectedStatus: controller.selectedStatus.value,
                            statusOptions: myProductStatusOptions,
                            onStatusChanged: controller.onStatusChanged,
                            onAddTap: controller.onAddProduct,
                          ),
                          const SizedBox(height: 12),
                          if (controller.isLoading.value &&
                              controller.filteredProducts.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color:
                                      MyProductScreenVariables.addButtonColor,
                                ),
                              ),
                            )
                          else if (controller.loadError.value.isNotEmpty &&
                              controller.filteredProducts.isEmpty)
                            _MyProductStateCard(
                              message: controller.loadError.value,
                              actionLabel: 'Retry',
                              onTap: () => controller.fetchProducts(),
                            )
                          else if (controller.filteredProducts.isEmpty)
                            const _MyProductStateCard(
                              message:
                                  'No products found for the current filter.',
                            )
                          else
                            ...controller.filteredProducts.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: MyProductCard(
                                  product: item,
                                  onView: () => controller.onViewProduct(item),
                                  onEdit: () => controller.onEditProduct(item),
                                  isDeleting:
                                      controller.deletingProductId.value ==
                                          item.id,
                                  onDelete: () =>
                                      controller.onDeleteProduct(item),
                                ),
                              );
                            }),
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

class _MyProductStateCard extends StatelessWidget {
  const _MyProductStateCard({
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MyProductScreenVariables.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: MyProductScreenVariables.secondaryTextColor,
            ),
          ),
          if (actionLabel != null && onTap != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyProductScreenVariables.addButtonColor,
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
