import 'package:biovue/core/services/app_flow_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppAccessMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final String? token = StorageService.token;
    if (token == null || token.trim().isEmpty) {
      return RouteSettings(name: AppRoute.getLoginscreen());
    }

    final String? createProfileRoute =
        AppFlowService.resolveCreateProfileRouteIfNeeded();
    if (createProfileRoute != null && createProfileRoute != route) {
      return RouteSettings(name: createProfileRoute);
    }

    return null;
  }
}
