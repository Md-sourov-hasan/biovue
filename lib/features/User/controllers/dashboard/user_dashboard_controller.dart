import 'dart:async';

import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_dashboard_model.dart';
import 'package:biovue/features/User/presentation/dashboard/models/premium_offer_banner_model.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_overview_model.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_overview_chart_model.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';
import 'package:biovue/features/User/presentation/dashboard/services/user_dashboard_service.dart';
import 'package:biovue/features/fitbit/models/fitbit_dashboard_sync_result.dart';
import 'package:biovue/features/fitbit/services/fitbit_connection_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class UserDashboardController extends GetxController {
  UserDashboardController({FitbitConnectionService? fitbitConnectionService})
      : _fitbitConnectionService =
            fitbitConnectionService ?? FitbitConnectionService();

  final RxInt selectedTrendTab = 0.obs;
  final Rx<UserDashboardModel> dashboardData = UserDashboardModel.dummy.obs;

  final RxBool isLoading = true.obs;
  final RxBool isChartLoading = false.obs;
  final RxBool isFitbitConnecting = false.obs;
  final RxBool hasFitbitConnection = false.obs;
  final RxString fitbitConnectionSummary = ''.obs;
  final RxList<DashboardHealthItem> fitbitHealthItems =
      <DashboardHealthItem>[].obs;
  final RxInt premiumOfferCurrentPage = 0.obs;
  final RxBool isPremiumOfferLoading = true.obs;
  final RxList<PremiumOfferBannerModel> premiumOfferBanners =
      <PremiumOfferBannerModel>[].obs;
  final Rx<UserOverviewModel?> overviewData = Rx<UserOverviewModel?>(null);
  final Rx<UserOverviewChartModel?> chartData =
      Rx<UserOverviewChartModel?>(null);

  final FitbitConnectionService _fitbitConnectionService;
  final MeasurementSystemController _measurementController =
      MeasurementSystemController.ensureRegistered();
  List<PremiumOfferBannerModel>? _premiumOfferImageUrls;
  Future<List<PremiumOfferBannerModel>>? _premiumOfferImageUrlsFuture;

  @override
  void onInit() {
    super.onInit();
    configurePremiumOfferCarousel();
    fetchDashboardData();
    restoreFitbitConnection();
  }

  @override
  void onClose() {
    _fitbitConnectionService.dispose();
    super.onClose();
  }

  void configurePremiumOfferCarousel({
    List<PremiumOfferBannerModel>? imageUrls,
    Future<List<PremiumOfferBannerModel>>? imageUrlsFuture,
  }) {
    final hasChanged = !identical(_premiumOfferImageUrls, imageUrls) ||
        !identical(_premiumOfferImageUrlsFuture, imageUrlsFuture);

    if (!hasChanged && premiumOfferBanners.isNotEmpty) {
      return;
    }

    _premiumOfferImageUrls = imageUrls;
    _premiumOfferImageUrlsFuture = imageUrlsFuture;
    _loadPremiumOfferImages();
  }

  Future<void> _loadPremiumOfferImages() async {
    isPremiumOfferLoading.value = true;

    List<PremiumOfferBannerModel> urls = const [];
    try {
      if (_premiumOfferImageUrlsFuture != null) {
        urls = await _premiumOfferImageUrlsFuture!;
      } else if (_premiumOfferImageUrls != null) {
        urls = _premiumOfferImageUrls!;
      } else {
        urls = await UserDashboardService.fetchBanners();
      }
    } catch (_) {
      urls = const <PremiumOfferBannerModel>[];
    }

    premiumOfferBanners.assignAll(
      urls.where((e) => e.imageUrl.trim().isNotEmpty).toList(),
    );
    premiumOfferCurrentPage.value = 0;
    isPremiumOfferLoading.value = false;
  }

  Future<void> refreshDashboard() async {
    await Future.wait<void>([
      fetchDashboardData(),
      _loadPremiumOfferImages(),
    ]);
  }

  void updatePremiumOfferCurrentPage(int index) {
    premiumOfferCurrentPage.value = index;
  }

  void updateSelectedTrendTab(int index) {
    selectedTrendTab.value = index;
    int days = 7;
    if (index == 1) days = 30;
    if (index == 2) days = 90;

    print("Trend tab changed to $index, fetching data for $days days");
    fetchChartData(days);
  }

  Future<void> fetchDashboardData() async {
    isLoading.value = true;
    isChartLoading.value = true;
    print("--- Initializing Dashboard Data Fetch ---");
    try {
      // Fetch overview and initial chart data (Weekly = 7 days)
      final overviewFuture = UserDashboardService.fetchOverview();
      final chartFuture = UserDashboardService.fetchOverviewChart(days: 7);

      final results = await Future.wait([overviewFuture, chartFuture]);

      overviewData.value = results[0] as UserOverviewModel?;
      if (overviewData.value != null) {
        final summary = overviewData.value!.data.summary;
        print('\x1B[96m==================================================\x1B[0m');
        print('\x1B[92m💚 [UserOverview API Success] Wellness Score: ${summary.wellnessScore}/${summary.wellnessMax} | Trend: ${summary.wellnessTrend}\x1B[0m');
        print('\x1B[96m==================================================\x1B[0m');
      } else {
        print('\x1B[31m❤️ [UserOverview API Error] Overview data is null\x1B[0m');
      }

      chartData.value = results[1] as UserOverviewChartModel?;
      if (chartData.value != null) {
        print(
            "Initial chart data (7 days) fetched: ${chartData.value!.charts.length} points");
        _updateDashboardModel(7);
      } else {
        print("Initial chart data is null");
      }
    } catch (e, stacktrace) {
      print("Error fetching user dashboard data: $e\n$stacktrace");
    } finally {
      isLoading.value = false;
      isChartLoading.value = false;
    }
  }

  Future<void> fetchChartData(int days) async {
    isChartLoading.value = true;
    print("--- Fetching Chart Data ($days days) ---");
    try {
      final data = await UserDashboardService.fetchOverviewChart(days: days);
      if (data != null) {
        chartData.value = data;
        print("Chart data updated successfully: ${data.charts.length} points");
        _updateDashboardModel(days);
      } else {
        print("Failed to fetch chart data for $days days");
      }
    } catch (e) {
      print("Error fetching chart data: $e");
    } finally {
      isChartLoading.value = false;
    }
  }

  void _updateDashboardModel(int days) {
    if (chartData.value == null) return;

    String label = "Total Progress";
    if (days == 7) label = "Last 7 Days";
    if (days == 30) label = "Last 30 Days";
    if (days == 90) label = "Last 90 Days";

    String progressValue = _measurementController.formatMetricWeightDelta(0);
    final charts = chartData.value!.charts;
    if (charts.isNotEmpty) {
      double? firstWeight;
      double? lastWeight;

      for (var c in charts) {
        if (c.weight != null) {
          firstWeight ??= c.weight;
          lastWeight = c.weight;
        }
      }

      if (firstWeight != null && lastWeight != null) {
        final diff = lastWeight - firstWeight;
        progressValue = _measurementController.formatMetricWeightDelta(diff);
      }
    }

    dashboardData.value = UserDashboardModel(
      welcomeTitle: chartData.value!.clientName != null
          ? 'Welcome, ${chartData.value!.clientName}!'
          : dashboardData.value.welcomeTitle,
      welcomeSubtitle: dashboardData.value.welcomeSubtitle,
      weightProgressLabel: label,
      weightProgressValue: progressValue,
    );
  }

  Future<void> _connectFitbit() async {
    if (isFitbitConnecting.value) return;

    isFitbitConnecting.value = true;
    try {
      final FitbitDashboardSyncResult result =
          await _fitbitConnectionService.connectAndLoadData();

      _applyFitbitResult(result);
      _startFitbitAutoSync();

      EasyLoading.showSuccess(
        'Your Fitbit data has been added to the dashboard.',
      );
    } catch (error) {
      EasyLoading.showError(
        'We could not connect to Fitbit right now. Please try again.',
      );
    } finally {
      isFitbitConnecting.value = false;
    }
  }

  void _disconnectFitbit() {
    unawaited(_fitbitConnectionService.disconnect());
    hasFitbitConnection.value = false;
    fitbitConnectionSummary.value = '';
    fitbitHealthItems.clear();

    EasyLoading.showInfo(
      'Fitbit has been disconnected from your dashboard.',
    );
  }

  Future<void> connectFitbit() => _connectFitbit();

  void disconnectFitbit() => _disconnectFitbit();

  Future<void> restoreFitbitConnection() async {
    try {
      final FitbitDashboardSyncResult? result =
          await _fitbitConnectionService.restoreAndLoadData();
      if (result == null) {
        return;
      }
      _applyFitbitResult(result);
      _startFitbitAutoSync();
    } catch (_) {
      hasFitbitConnection.value = false;
      fitbitConnectionSummary.value = '';
      fitbitHealthItems.clear();
    }
  }

  void _startFitbitAutoSync() {
    _fitbitConnectionService.startAutoSync(
      onData: _applyFitbitResult,
      onError: (_) {},
    );
  }

  void _applyFitbitResult(FitbitDashboardSyncResult result) {
    hasFitbitConnection.value = true;
    fitbitConnectionSummary.value =
        '${result.deviceName} | ${result.syncedAtLabel}';
    fitbitHealthItems.assignAll(result.healthItems);
  }
}
