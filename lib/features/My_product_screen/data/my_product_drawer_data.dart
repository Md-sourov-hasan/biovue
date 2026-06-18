import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';

final List<GlobalDrawerItem> myProductDrawerItems = <GlobalDrawerItem>[
  GlobalDrawerItem(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    route: AppRoute.getDashboardScreenModuleRoute(),
  ),
  GlobalDrawerItem(
    label: 'My products',
    icon: Icons.inventory_2_outlined,
    route: AppRoute.getMyProductScreenModuleRoute(),
  ),
  GlobalDrawerItem(
    label: 'Add new Product',
    icon: Icons.add_box_outlined,
    route: AppRoute.getAddNewProductScreenModuleRoute(),
  ),
  GlobalDrawerItem(
    label: 'Client',
    icon: Icons.groups_outlined,
    route: AppRoute.getSupplierClientHubRoute(),
  ),
  GlobalDrawerItem(
    label: 'setting',
    icon: Icons.settings_outlined,
    route: AppRoute.getProfileSetting(),
  ),
];
