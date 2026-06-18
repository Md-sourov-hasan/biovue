import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';

final List<GlobalDrawerItem> dashboardDrawerItems = <GlobalDrawerItem>[
  GlobalDrawerItem(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    route: AppRoute.getDashboardScreenModuleRoute(),
    professionalFeature: ProfessionalPlanFeature.supplierDashboard,
  ),
  GlobalDrawerItem(
    label: 'My Products',
    icon: Icons.inventory_2_outlined,
    route: AppRoute.getMyProductScreenModuleRoute(),
    professionalFeature: ProfessionalPlanFeature.supplierProducts,
  ),
  GlobalDrawerItem(
    label: 'Add New Product',
    icon: Icons.add_box_outlined,
    route: AppRoute.getAddNewProductScreenModuleRoute(),
    professionalFeature: ProfessionalPlanFeature.supplierAddProduct,
  ),
  GlobalDrawerItem(
    label: 'Clients',
    icon: Icons.groups_outlined,
    route: AppRoute.getSupplierClientHubRoute(),
    professionalFeature: ProfessionalPlanFeature.supplierClients,
  ),
  GlobalDrawerItem(
    label: 'Settings',
    icon: Icons.settings_outlined,
    route: AppRoute.getProfileSetting(),
    professionalFeature: ProfessionalPlanFeature.profile,
  ),
];
