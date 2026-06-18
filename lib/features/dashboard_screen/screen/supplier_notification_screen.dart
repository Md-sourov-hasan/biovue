import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/notification_screen_content.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_data.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_drawer_data.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierNotificationScreen extends StatelessWidget {
  const SupplierNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardScreenVariables.backgroundColor,
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showLogoBadge: false,
        titleText: 'Notifications',
        subtitleText: 'Recent supplier alerts and updates',
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: GlobalAppDrawer(
        selectedIndex: 0,
        customItems: dashboardDrawerItems,
        onItemTap: _onDrawerItemTap,
      ),
      body: const NotificationScreenContent(),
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
