import 'dart:async';
import 'package:biovue/core/core.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class WelcomeController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isPreparing = false.obs;

  // final String userEmail = 'kenzi.lawson@example.com';

  String get title => 'Welcome to BioVue!';
  String get subtitleLine1 =>
      'Your individual account has been successfully\ncreated. Go to dashboard or buy a plan to get unlimited access.';
  String get buttonLabel => 'Go to Dashboard';
  String get buttonLoadingLabel => 'Loading...';

  @override
  void onInit() {
    super.onInit();
    final bool preparing =
        (Get.arguments is Map) && ((Get.arguments as Map)['preparing'] == true);
    if (preparing) {
      isPreparing.value = true;
      _triggerInsightsFetch();
      Timer(const Duration(seconds: 6), () {
        if (!isClosed) {
          isPreparing.value = false;
        }
      });
    }
  }

  void _triggerInsightsFetch() {
    final String userIdRaw = (StorageService.userId ?? '').trim();
    if (userIdRaw.isEmpty) return;

    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) return;

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    final String authToken = '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';

    final dynamic userIdPayload = int.tryParse(userIdRaw) ?? userIdRaw.trim();
    unawaited(Future.wait([
      NetworkCaller().postRequest(
        ApiEndpoints.insightsFetch,
        body: {'user_id': userIdPayload},
        token: authToken,
      ),
      NetworkCaller().postRequest(
        ApiEndpoints.futureInsightsFetch,
        body: {
          'user_id': userIdPayload,
          'timeframe': '5 years',
        },
        token: authToken,
      ),
    ]).then((results) {
      final insightsResponse = results[0];
      final futureInsightsResponse = results[1];
      AppLoggerHelper.debug("Insights from Welcome: $insightsResponse");
      AppLoggerHelper.debug("Future Insights from Welcome: $futureInsightsResponse");
    }).catchError((error) {
      AppLoggerHelper.error('Insights background fetch failed in Welcome', error);
    }));
  }

  Future<void> onGoToDashboard() async {
    if (isLoading.value) {
      return;
    }

    isLoading.value = true;

    try {
      EasyLoading.show(
        status: 'Loading...',
        maskType: EasyLoadingMaskType.black,
      );
      await Future.delayed(const Duration(milliseconds: 150));

      final String? role = StorageService.role;
      final String? professionType = StorageService.professionType;
      final String planId = (StorageService.planId ?? '').trim();
      final String planName = (StorageService.planName ?? '').trim();
      final bool needsProfile = StorageService.shouldRouteToCameraAccess();
      final bool hasPlan = planId.isNotEmpty &&
          planId != 'null' &&
          planName.isNotEmpty &&
          planName != 'null';

      String targetRoute;
      Object? arguments;
      String loadingMessage;

      if (needsProfile) {
        targetRoute = AppRoute.getCameraAccess();
        loadingMessage = 'Let’s finish setting up your profile.';
      } else if (!hasPlan) {
        targetRoute = AppRoute.getPricingList();
        arguments = {
          'plan_type': _resolvePlanType(
            role: role,
            professionType: professionType,
          ),
        };
        loadingMessage = 'Choose a plan to continue.';
      } else {
        targetRoute = _getRouteByProfessionType(professionType);
        loadingMessage = 'Opening your dashboard.';
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          EasyLoading.showSuccess(loadingMessage);
          if (arguments != null) {
            Get.offAllNamed(targetRoute, arguments: arguments);
          } else {
            Get.offAllNamed(targetRoute);
          }
        } catch (_) {
          _showError('We could not open the next screen. Please try again.');
        }
      });
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      EasyLoading.dismiss();
      isLoading.value = false;
    }
  }

  String _getRouteByProfessionType(String? professionType) {
    if (professionType == null ||
        professionType.isEmpty ||
        professionType == 'null') {
      return AppRoute.getUserMenubar();
    }

    switch (professionType.toLowerCase()) {
      case 'trainer_coach':
        return AppRoute.getTrainerDashboard();
      case 'nutritionist':
        return AppRoute.getNutritionistDashboard();
      case 'supplement_supplier':
        return AppRoute.getDashboardScreenModuleRoute();
      default:
        return AppRoute.getUserMenubar();
    }
  }

  void _showError(String message) {
    EasyLoading.showError(message);
  }

  String _resolvePlanType({
    required String? role,
    required String? professionType,
  }) {
    final String normalizedRole = (role ?? '').trim().toLowerCase();
    final String normalizedProfession =
        (professionType ?? '').trim().toLowerCase();
    if (normalizedRole == 'professional') {
      return 'professional';
    }
    if (normalizedProfession == 'trainer_coach' ||
        normalizedProfession == 'nutritionist' ||
        normalizedProfession == 'supplement_supplier') {
      return 'professional';
    }
    return 'individual';
  }

  @override
  void onClose() {
    super.onClose();
  }
}
