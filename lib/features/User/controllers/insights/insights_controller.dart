import 'dart:async';

import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/insights/data/insights_api_service.dart';
import 'package:biovue/features/User/presentation/insights/models/insights_model.dart';
import 'package:get/get.dart';

class InsightsController extends GetxController {
  InsightsController({InsightsApiService? service})
      : _service = service ?? InsightsApiService();

  final InsightsApiService _service;

  final Rxn<InsightsViewModel> insightsData = Rxn<InsightsViewModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<FutureInsightsViewModel> futureInsightsData =
      Rxn<FutureInsightsViewModel>();
  final RxBool isFutureLoading = false.obs;
  final RxString futureErrorMessage = ''.obs;
  final RxInt selectedTabIndex = 0.obs;

  void selectTab(int index) {
    selectedTabIndex.value = index;
  }

  Future<void> fetchInsights() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.insights)) {
      insightsData.value = null;
      isLoading.value = false;
      errorMessage.value = '';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      insightsData.value = await _service.getInsights();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFutureInsights() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.insights)) {
      futureInsightsData.value = null;
      isFutureLoading.value = false;
      futureErrorMessage.value = '';
      return;
    }

    isFutureLoading.value = true;
    futureErrorMessage.value = '';

    try {
      futureInsightsData.value = await _service.getFutureInsights();
    } catch (e) {
      futureErrorMessage.value = e.toString();
    } finally {
      isFutureLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(fetchInsights());
  }
}
