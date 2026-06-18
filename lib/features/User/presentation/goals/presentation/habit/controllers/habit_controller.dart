import 'dart:async';

import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/data/card_data_api_service.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/data/habit_details_api_service.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/data/habit_log_api_service.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/card_data_model.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:biovue/features/fitbit/models/fitbit_dashboard_sync_result.dart';
import 'package:biovue/features/fitbit/services/fitbit_connection_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HabitController extends GetxController {
  final CardDataApiService _cardDataApiService = CardDataApiService();
  final HabitDetailsApiService _habitDetailsApiService =
      HabitDetailsApiService();
  final HabitLogApiService _habitLogApiService = HabitLogApiService();
  final FitbitConnectionService _fitbitConnectionService =
      FitbitConnectionService();

  final Rx<HabitsViewModel> viewModel = HabitsViewModel.empty().obs;
  final RxBool isLoadingCardData = false.obs;
  final RxBool isLoadingHabitDetails = false.obs;
  final RxBool isSyncingFromDevice = false.obs;
  final RxInt selectedHabitIndex = 0.obs;
  final RxInt selectedProgressTab = 0.obs;

  final Map<String, TextEditingController> _logControllers = {};

  HabitDashboardItemModel get selectedHabit {
    final model = viewModel.value;
    final safeIndex =
        selectedHabitIndex.value.clamp(0, model.habitItems.length - 1);
    return model.habitItems[safeIndex];
  }

  HabitDetailModel get currentDetail {
    final model = viewModel.value;
    return model.habitDetails[selectedHabit.title] ?? model.defaultDetail;
  }

  @override
  void onInit() {
    super.onInit();
    _initSelectionsForCurrentHabit();
    unawaited(_loadInitialHabitData());
  }

  Future<void> _loadInitialHabitData() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.habits)) {
      isLoadingCardData.value = false;
      isLoadingHabitDetails.value = false;
      return;
    }

    await refreshCardData();
    await refreshSelectedHabitDetails();
  }

  void selectHabit(int index) {
    selectedHabitIndex.value = index;
    _initSelectionsForCurrentHabit();
    refreshSelectedHabitDetails();
  }

  void selectProgressTab(int index) {
    selectedProgressTab.value = index;
    refreshSelectedHabitDetails();
  }

  Future<void> refreshCardData() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.habits)) {
      isLoadingCardData.value = false;
      return;
    }

    try {
      isLoadingCardData.value = true;
      final response = await _cardDataApiService.getCardData();
      _applyConsistencyMetrics(response.data.consistencyMetrics);
    } catch (error) {
      EasyLoading.showError(
        _friendlyLoadError(
          error,
          fallback: 'We could not load your habit summary right now.',
        ),
        duration: const Duration(seconds: 2),
      );
    } finally {
      isLoadingCardData.value = false;
    }
  }

  void _applyConsistencyMetrics(List<ConsistencyMetricModel> metrics) {
    const iconMap = <String, IconData>{
      'sleep': Icons.bed_outlined,
      'activity': LucideIcons.activity,
      'hydration': Icons.water_drop_outlined,
      'nutrition': LucideIcons.apple,
      'stress': Icons.sentiment_neutral,
    };

    final fallbackItems = viewModel.value.habitItems;
    final updatedItems = <HabitDashboardItemModel>[];

    for (final fallback in fallbackItems) {
      ConsistencyMetricModel? metric;
      for (final item in metrics) {
        if (item.title.toLowerCase() == fallback.title.toLowerCase()) {
          metric = item;
          break;
        }
      }

      final ratioLabel = metric?.ratio ?? fallback.ratioLabel;
      final ratioMatch = RegExp(r'^(\d+)').firstMatch(ratioLabel);
      final filled = int.tryParse(ratioMatch?.group(1) ?? '') ?? 0;
      final statusText = (metric?.status ?? '').toLowerCase();

      updatedItems.add(
        HabitDashboardItemModel(
          title: fallback.title,
          weeklyAverage: metric?.avg ?? fallback.weeklyAverage,
          consistencyDays: filled.clamp(0, 7),
          ratioLabel: ratioLabel,
          icon: iconMap[fallback.title.toLowerCase()] ?? fallback.icon,
          status: statusText.contains('track')
              ? HabitStatusType.onTrack
              : HabitStatusType.needAttention,
        ),
      );
    }

    viewModel.value = HabitsViewModel(
      habitItems: updatedItems,
      focusTrendText: viewModel.value.focusTrendText,
      habitDetails: viewModel.value.habitDetails,
    );
  }

  int get _selectedDays {
    const periods = <int>[7, 30, 90];
    final safeIndex = selectedProgressTab.value.clamp(0, periods.length - 1);
    return periods[safeIndex];
  }

  Future<void> refreshSelectedHabitDetails() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.habits)) {
      isLoadingHabitDetails.value = false;
      return;
    }

    try {
      isLoadingHabitDetails.value = true;
      await _fetchAiSuggestions();
      await _fetchSelectedHabitReport();
      await _fetchGoalTargets();
    } catch (error) {
      EasyLoading.showError(
        _friendlyLoadError(
          error,
          fallback: 'We could not load this habit detail right now.',
        ),
        duration: const Duration(seconds: 2),
      );
    } finally {
      isLoadingHabitDetails.value = false;
    }
  }

  Future<void> _fetchAiSuggestions() async {
    final userId = StorageService.userId;
    if (userId == null || userId.isEmpty) {
      return;
    }

    final response =
        await _habitDetailsApiService.getAiHabitSuggestions(userId);
    final updatedDetails =
        Map<String, HabitDetailModel>.from(viewModel.value.habitDetails);
    final updatedItems = viewModel.value.habitItems.map((item) {
      final apiKey = item.title.toLowerCase();
      final suggestion = response.habits[apiKey];
      if (suggestion == null) {
        return item;
      }

      final titleKey = _titleFromApiKey(apiKey);
      final currentDetail = updatedDetails[titleKey];
      if (currentDetail != null) {
        updatedDetails[titleKey] = currentDetail.copyWith(
          whyText: suggestion.whyThisMatters,
          insight: currentDetail.insight.copyWith(
            description: suggestion.biovueInsights,
          ),
        );
      }

      return item.copyWith(
        status: _statusFromApi(suggestion.status),
      );
    }).toList(growable: false);

    viewModel.value = HabitsViewModel(
      habitItems: updatedItems,
      focusTrendText: response.focusOnTrends,
      habitDetails: updatedDetails,
    );
  }

  Future<void> _fetchSelectedHabitReport() async {
    switch (currentDetail.title) {
      case 'Sleep':
        await _fetchSleepReport();
        break;
      case 'Activity':
        await _fetchActivityReport();
        break;
      case 'Hydration':
        await _fetchHydrationReport();
        break;
      case 'Nutrition':
        await _fetchNutritionReport();
        break;
      case 'Stress':
        await _fetchStressReport();
        break;
    }
  }

  Future<void> _fetchSleepReport() async {
    final response =
        await _habitDetailsApiService.getSleepReport(_selectedDays);
    _updateHabitDetail(
      'Sleep',
      (detail) => detail.copyWith(
        reportPeriod: _effectivePeriod(response.period),
        progressSubtitle: _effectivePeriod(response.period),
        trendSubtitle: _effectivePeriod(response.period),
        targetValue: response.sleepTarget,
        weeklyAverage: response.averageSleep,
        consistency: response.consistency,
        daysLogged: response.totalLogged,
        progressPoints: response.progressPoints,
        professionNotes: _mapProfessionNotes(response.professionNotes),
        chartLabels: response.labels,
      ),
    );
  }

  Future<void> _fetchActivityReport() async {
    final response =
        await _habitDetailsApiService.getActivityReport(_selectedDays);
    _updateHabitDetail(
      'Activity',
      (detail) => detail.copyWith(
        reportPeriod: _effectivePeriod(response.period),
        progressSubtitle: _effectivePeriod(response.period),
        trendSubtitle: _effectivePeriod(response.period),
        targetValue: response.stepsTarget,
        weeklyAverage: response.averageSteps,
        consistency: response.consistency,
        daysLogged: _currentRatioFor('Activity'),
        bestStreak: response.bestStreak,
        currentTrend: response.currentTrend,
        progressPoints: response.progressPoints,
        professionNotes: _mapProfessionNotes(response.professionNotes),
        chartLabels: response.labels,
      ),
    );
  }

  Future<void> _fetchHydrationReport() async {
    final response =
        await _habitDetailsApiService.getHydrationReport(_selectedDays);
    _updateHabitDetail(
      'Hydration',
      (detail) => detail.copyWith(
        reportPeriod: _effectivePeriod(response.period),
        progressSubtitle: _effectivePeriod(response.period),
        trendSubtitle: _effectivePeriod(response.period),
        targetValue: response.waterTarget,
        weeklyAverage: response.averageWater,
        consistency: response.consistency,
        daysLogged: _currentRatioFor('Hydration'),
        bestStreak: response.bestStreak,
        currentTrend: response.currentTrend,
        progressPoints: response.progressPoints,
        professionNotes: _mapProfessionNotes(response.professionNotes),
        chartLabels: response.labels,
      ),
    );
  }

  Future<void> _fetchNutritionReport() async {
    final response =
        await _habitDetailsApiService.getNutritionReport(_selectedDays);
    final userId = StorageService.userId;
    final aiTarget = userId == null || userId.isEmpty
        ? null
        : await _habitDetailsApiService.getAiNutritionSuggestedTarget(userId);

    _updateHabitDetail(
      'Nutrition',
      (detail) => detail.copyWith(
        reportPeriod: _effectivePeriod(response.period),
        progressSubtitle: _effectivePeriod(response.period),
        trendSubtitle: _effectivePeriod(response.period),
        targetValue: aiTarget?.targetValue ?? detail.targetValue,
        targetNote: aiTarget?.targetNote ?? detail.targetNote,
        weeklyAverage: response.average,
        consistency: response.consistency,
        daysLogged: _currentRatioFor('Nutrition'),
        bestStreak: response.bestStreak,
        currentTrend: response.currentTrend,
        proteinPercentages: response.proteinPercentages,
        carbsPercentages: response.carbsPercentages,
        fatsPercentages: response.fatsPercentages,
        professionNotes: const [],
        chartLabels: response.labels,
        coachNote: response.bioInsight.isEmpty
            ? detail.coachNote
            : detail.insight.copyWith(
                title: 'REPORT INSIGHT',
                description: response.bioInsight,
                backgroundColor: const Color(0xFFFDF3D6),
                borderColor: const Color(0xFFF8D98A),
                icon: Icons.insights_outlined,
                titleColor: const Color(0xFFB45309),
              ),
      ),
    );
  }

  Future<void> _fetchStressReport() async {
    final response =
        await _habitDetailsApiService.getStressReport(_selectedDays);
    _updateHabitDetail(
      'Stress',
      (detail) => detail.copyWith(
        reportPeriod: _effectivePeriod(response.period),
        progressSubtitle: _effectivePeriod(response.period),
        trendSubtitle: _effectivePeriod(response.period),
        weeklyAverage: response.average,
        consistency: response.consistency,
        daysLogged: _currentRatioFor('Stress'),
        bestStreak: response.bestStreak,
        currentTrend: response.currentTrend,
        progressPoints: response.progressPoints,
        professionNotes: _mapProfessionNotes(response.professionNotes),
        chartLabels: response.labels,
      ),
    );
  }

  Future<void> _fetchGoalTargets() async {
    final UserGoalsResponse? response =
        await _habitDetailsApiService.getGoals();
    final UserGoalItem? goal = response?.goal;
    if (goal == null) {
      return;
    }

    _updateHabitDetail(
      'Sleep',
      (detail) => detail.copyWith(
        targetValue: _sleepGoalLabel(goal),
        targetNote: 'Sleep target',
      ),
    );

    _updateHabitDetail(
      'Hydration',
      (detail) => detail.copyWith(
        targetValue: _hydrationGoalLabel(goal),
        targetNote: 'Daily water goal',
      ),
    );

    _updateHabitDetail(
      'Activity',
      (detail) => detail.copyWith(
        targetValue: _activityGoalLabel(goal),
        targetNote: _activityGoalNote(goal),
      ),
    );

    final String stressTarget = _stressGoalLabel(goal);
    _updateHabitDetail(
      'Stress',
      (detail) => detail.copyWith(
        targetValue: stressTarget.isEmpty ? detail.targetValue : stressTarget,
        targetNote: '',
      ),
    );
  }

  void _updateHabitDetail(
    String title,
    HabitDetailModel Function(HabitDetailModel detail) transform,
  ) {
    final updatedDetails =
        Map<String, HabitDetailModel>.from(viewModel.value.habitDetails);
    final current = updatedDetails[title];
    if (current == null) {
      return;
    }

    updatedDetails[title] = transform(current);
    viewModel.value = HabitsViewModel(
      habitItems: viewModel.value.habitItems,
      focusTrendText: viewModel.value.focusTrendText,
      habitDetails: updatedDetails,
    );
  }

  String _currentRatioFor(String title) {
    for (final item in viewModel.value.habitItems) {
      if (item.title == title) {
        return item.ratioLabel;
      }
    }
    return '';
  }

  HabitStatusType _statusFromApi(String value) {
    final normalized = value.toLowerCase();
    return normalized.contains('track')
        ? HabitStatusType.onTrack
        : HabitStatusType.needAttention;
  }

  String _sleepGoalLabel(UserGoalItem goal) {
    final String value = goal.sleepTarget.trim();
    return value.isEmpty ? '' : '$value hrs';
  }

  String _hydrationGoalLabel(UserGoalItem goal) {
    final int? value = goal.waterTarget;
    return value == null ? '' : '$value glasses';
  }

  String _activityGoalLabel(UserGoalItem goal) {
    final int? value = goal.dailyStepGoal;
    return value == null ? '' : '$value steps';
  }

  String _activityGoalNote(UserGoalItem goal) {
    final int? workouts = goal.weeklyWorkoutGoal;
    return workouts == null ? '' : '$workouts workouts/week';
  }

  String _stressGoalLabel(UserGoalItem goal) {
    final String value = goal.targetWeight.trim();
    return value.isEmpty ? '' : '$value kg';
  }

  String _titleFromApiKey(String key) {
    switch (key) {
      case 'sleep':
        return 'Sleep';
      case 'activity':
        return 'Activity';
      case 'hydration':
        return 'Hydration';
      case 'nutrition':
        return 'Nutrition';
      case 'stress':
        return 'Stress';
      default:
        return key;
    }
  }

  List<HabitProfessionNoteModel> _mapProfessionNotes(
    List<HabitProfessionNoteResponse> notes,
  ) {
    return notes
        .where((item) => item.note.trim().isNotEmpty)
        .map(
          (item) => HabitProfessionNoteModel(
            note: item.note,
            providerName: item.providerName,
            createdAt: item.createdAt,
          ),
        )
        .toList(growable: false);
  }

  void _initSelectionsForCurrentHabit() {
    final currentKeys = currentDetail.logFields.map((e) => e.keyName).toSet();
    final removedKeys = _logControllers.keys
        .where((key) => !currentKeys.contains(key))
        .toList(growable: false);

    for (final key in removedKeys) {
      _logControllers.remove(key)?.dispose();
    }

    for (final field in currentDetail.logFields) {
      _logControllers.putIfAbsent(field.keyName, TextEditingController.new);
    }
  }

  TextEditingController controllerForLogField(String keyName) {
    _initSelectionsForCurrentHabit();
    return _logControllers.putIfAbsent(keyName, TextEditingController.new);
  }

  bool get canSyncCurrentHabitFromDevice {
    const supportedKeys = <String>{
      'daily_steps',
      'sleep_hours',
      'weight',
      'water_glasses',
    };
    return currentDetail.logFields.any(
      (field) => supportedKeys.contains(field.keyName),
    );
  }

  Future<void> syncCurrentHabitFromDevice() async {
    if (isSyncingFromDevice.value) return;
    if (!canSyncCurrentHabitFromDevice) {
      EasyLoading.showInfo(
        'This habit does not have device fields to sync yet.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    isSyncingFromDevice.value = true;
    try {
      final FitbitDashboardSyncResult? restoredResult =
          await _fitbitConnectionService.restoreAndLoadData();
      final FitbitDashboardSyncResult result =
          restoredResult ?? await _fitbitConnectionService.connectAndLoadData();

      _applyFitbitDataToCurrentInputs(result);
      EasyLoading.showSuccess(
        'Device data synced. You can still edit the values before saving.',
        duration: const Duration(seconds: 2),
      );
    } catch (error) {
      EasyLoading.showError(
        _friendlyDeviceSyncError(error),
        duration: const Duration(seconds: 2),
      );
    } finally {
      isSyncingFromDevice.value = false;
    }
  }

  Future<void> saveTodayHabit() async {
    final hasAnyInput = currentDetail.logFields.any(
      (field) => controllerForLogField(field.keyName).text.trim().isNotEmpty,
    );

    if (!hasAnyInput) {
      EasyLoading.showError(
        'Please fill at least one field before saving.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    try {
      EasyLoading.show(
          status: 'Saving ${currentDetail.title.toLowerCase()}...');
      final String userId = StorageService.userId ?? '';
      switch (currentDetail.title) {
        case 'Sleep':
          await _habitLogApiService.createSleepLog(
            body: _buildSleepPayload(),
            logDate: _currentLogDate(),
            userId: userId,
          );
          break;
        case 'Nutrition':
          await _habitLogApiService.createNutritionLog(
            body: _buildNutritionPayload(),
            logDate: _currentLogDate(),
            userId: userId,
          );
          break;
        case 'Activity':
          await _habitLogApiService.createActivityLog(
            body: _buildActivityPayload(),
            logDate: _currentLogDate(),
            userId: userId,
          );
          break;
        case 'Stress':
          await _habitLogApiService.createStressLog(
            body: _buildStressPayload(),
            logDate: _currentLogDate(),
            userId: userId,
          );
          break;
        case 'Hydration':
          await _habitLogApiService.createHydrationLog(
            body: _buildHydrationPayload(),
            logDate: _currentLogDate(),
            userId: userId,
          );
          break;
      }

      _clearCurrentHabitInputs();
      await refreshCardData();
      await refreshSelectedHabitDetails();
      EasyLoading.showSuccess(
        '${currentDetail.title} log saved successfully',
        duration: const Duration(seconds: 2),
      );
      if (Get.isOverlaysOpen == false && Get.key.currentContext != null) {
        Get.back();
      } else if (Get.key.currentContext != null) {
        Get.back();
      }
    } catch (error) {
      final String message = _friendlyHabitLogError(error);
      final bool isDuplicate = _isDuplicateLogError(message);
      if (isDuplicate) {
        EasyLoading.showInfo(
          message,
          duration: const Duration(seconds: 2),
        );
        return;
      }
      EasyLoading.showError(
        message,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void _clearCurrentHabitInputs() {
    for (final field in currentDetail.logFields) {
      _logControllers[field.keyName]?.clear();
    }
  }

  Map<String, dynamic> _buildSleepPayload() {
    final userId = int.tryParse(StorageService.userId ?? '');
    return {
      if (userId != null) 'user_id': userId,
      'weight': _readNum('weight'),
      'daily_steps': _readInt('daily_steps'),
      'sleep_hours': _readNum('sleep_hours'),
      'water_glasses': _readInt('water_glasses'),
      'log_date': _currentLogDateTime(),
    };
  }

  Map<String, dynamic> _buildNutritionPayload() {
    return {
      'log_date': _currentLogDate(),
      'meal_balance': _readText('meal_balance'),
      'protein_servings': _readInt('protein_servings'),
      'vegetable_servings': _readInt('vegetable_servings'),
      'carb_quality': _readText('carb_quality'),
      'fat_sources': _readText('fat_sources'),
    };
  }

  Map<String, dynamic> _buildActivityPayload() {
    return {
      'log_date': _currentLogDate(),
      'weight': _readNum('weight'),
      'daily_steps': _readInt('daily_steps'),
      'sleep_hours': _readNum('sleep_hours'),
      'water_glasses': _readInt('water_glasses'),
    };
  }

  Map<String, dynamic> _buildStressPayload() {
    return {
      'log_date': _currentLogDate(),
      'stress_level': _readInt('stress_level'),
      'mood': _readText('mood'),
      'description': _readText('description'),
    };
  }

  Map<String, dynamic> _buildHydrationPayload() {
    return {
      'weight': _readNum('weight'),
      'daily_steps': _readInt('daily_steps'),
      'sleep_hours': _readNum('sleep_hours'),
      'water_glasses': _readInt('water_glasses'),
      'log_date': _currentLogDate(),
    };
  }

  void _applyFitbitDataToCurrentInputs(FitbitDashboardSyncResult result) {
    final Map<String, String> values = <String, String>{
      'daily_steps': (result.steps ?? 0).toString(),
      'sleep_hours': _formatDeviceSleepHours(result.sleepHours),
      'weight': '0',
      'water_glasses': '0',
    };

    for (final field in currentDetail.logFields) {
      final String? value = values[field.keyName];
      if (value == null) {
        continue;
      }
      controllerForLogField(field.keyName).text = value;
    }
  }

  String _formatDeviceSleepHours(double? value) {
    if (value == null || value <= 0) {
      return '0';
    }
    return value.toStringAsFixed(1);
  }

  String _readText(String key) {
    return controllerForLogField(key).text.trim();
  }

  int _readInt(String key) {
    return int.tryParse(_readText(key)) ?? 0;
  }

  num _readNum(String key) {
    return num.tryParse(_readText(key)) ?? 0;
  }

  String _currentLogDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  String _currentLogDateTime() {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
  }

  String _effectivePeriod(String apiPeriod) {
    if (apiPeriod.isNotEmpty) {
      return apiPeriod;
    }
    return 'Past $_selectedDays Days';
  }

  String _friendlyHabitLogError(Object error) {
    final String raw = error.toString().replaceFirst('Exception: ', '').trim();
    if (_isDuplicateLogError(raw)) {
      return 'You already logged ${currentDetail.title.toLowerCase()} for today.';
    }
    return raw;
  }

  String _friendlyDeviceSyncError(Object error) {
    final String raw = error.toString().replaceFirst('Exception: ', '').trim();
    if (raw.isEmpty) {
      return 'We could not sync data from your device right now.';
    }
    if (raw.toLowerCase().contains('cancelled')) {
      return 'Fitbit connection was cancelled.';
    }
    return raw;
  }

  String _friendlyLoadError(Object error, {required String fallback}) {
    final String raw = error.toString().replaceFirst('Exception: ', '').trim();
    if (raw.isEmpty) {
      return fallback;
    }
    final String lower = raw.toLowerCase();
    if (lower.contains('socket') ||
        lower.contains('network') ||
        lower.contains('connection') ||
        lower.contains('timed out')) {
      return 'Network issue detected. Please check your connection and try again.';
    }
    if (lower.contains('unauthorized') || lower.contains('401')) {
      return 'Session expired. Please log in again.';
    }
    return fallback;
  }

  bool _isDuplicateLogError(String message) {
    final String lower = message.toLowerCase();
    return lower.contains('duplicate entry') ||
        lower.contains('integrity constraint violation') ||
        lower.contains('_user_id_log_date_unique');
  }

  @override
  void onClose() {
    _fitbitConnectionService.dispose();
    for (final controller in _logControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }
}
