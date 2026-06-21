import 'dart:math' as math;

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/plan_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/projection/models/projection_model.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

enum UserPlanFeature {
  dashboard,
  projection,
  projectionGallery,
  assignedPrograms,
  insights,
  habits,
  scheduleReminders,
  support,
  message,
  settings,
}

extension UserPlanFeatureLabel on UserPlanFeature {
  String get title {
    switch (this) {
      case UserPlanFeature.dashboard:
        return 'Dashboard';
      case UserPlanFeature.projection:
        return 'Projection';
      case UserPlanFeature.projectionGallery:
        return 'Projection Gallery';
      case UserPlanFeature.assignedPrograms:
        return 'Assigned Programs';
      case UserPlanFeature.insights:
        return 'Insights';
      case UserPlanFeature.habits:
        return 'Habits';
      case UserPlanFeature.scheduleReminders:
        return 'Schedule & Reminders';
      case UserPlanFeature.support:
        return 'Support';
      case UserPlanFeature.message:
        return 'Message';
      case UserPlanFeature.settings:
        return 'Settings';
    }
  }
}

class UserPlanAccessController extends GetxController {
  UserPlanAccessController({
    PlanService? planService,
    NetworkCaller? networkCaller,
  })  : _planService = planService ?? PlanService(),
        _networkCaller = networkCaller ?? NetworkCaller();

  static const Duration _refreshWindow = Duration(seconds: 25);

  final PlanService _planService;
  final NetworkCaller _networkCaller;

  final RxBool isLoading = false.obs;
  final RxBool hasResolvedSnapshot = false.obs;
  final Rxn<PlanDetails> activePlan = Rxn<PlanDetails>();
  final RxInt projectionLimit = 0.obs;
  final RxInt projectionsUsed = 0.obs;
  final RxInt projectionsRemaining = 0.obs;
  final RxInt cycleTotalDays = 0.obs;
  final RxInt cycleDaysLeft = 0.obs;
  final Rxn<DateTime> cycleExpiresAt = Rxn<DateTime>();
  final RxBool isPlanExpired = false.obs;

  DateTime? _lastRefreshedAt;
  bool _isRefreshing = false;
  int? _activePlanId;

  static UserPlanAccessController ensureRegistered() {
    if (Get.isRegistered<UserPlanAccessController>()) {
      return Get.find<UserPlanAccessController>();
    }
    return Get.put(UserPlanAccessController(), permanent: true);
  }

  @override
  void onInit() {
    super.onInit();
    refreshIfNeeded(force: true);
  }

  bool get hasPlan => (_activePlanId ?? 0) > 0;

  String get activePlanName {
    final String fromResponse = (activePlan.value?.name ?? '').trim();
    if (fromResponse.isNotEmpty) {
      return fromResponse;
    }
    final String fromStorage = (StorageService.planName ?? '').trim();
    if (fromStorage.isNotEmpty) {
      return fromStorage;
    }
    return 'Guest';
  }

  String get projectionCreditLabel {
    if (!hasPlan) {
      return 'Upgrade to unlock premium features';
    }

    final int limit = projectionLimit.value;
    if (limit <= 0) {
      return 'No projection credits available';
    }

    return 'Projection credits: ${projectionsRemaining.value}/$limit';
  }

  String get compactProjectionCreditsLabel {
    if (!hasPlan) {
      return '0';
    }
    return projectionsRemaining.value.clamp(0, 9999).toString();
  }

  int get effectiveCycleTotalDays {
    if (cycleTotalDays.value > 0) {
      return cycleTotalDays.value;
    }

    final int fromPlan = activePlan.value?.duration ?? 0;
    if (fromPlan > 0) {
      return fromPlan;
    }

    return StorageService.planDuration;
  }

  int get expiryWarningThresholdDays {
    final int totalDays = effectiveCycleTotalDays;
    if (totalDays <= 0) {
      return 0;
    }
    if (totalDays <= 7) {
      return 2;
    }
    if (totalDays <= 31) {
      return 7;
    }
    if (totalDays <= 186) {
      return 30;
    }
    return 60;
  }

  bool get isExpiryInWarningWindow {
    if (!hasPlan || isPlanExpired.value || cycleExpiresAt.value == null) {
      return false;
    }
    return cycleDaysLeft.value <= expiryWarningThresholdDays;
  }

  bool get showRedProjectionAlert {
    if (!hasPlan) {
      return true;
    }
    if (isPlanExpired.value) {
      return true;
    }
    if (isExpiryInWarningWindow) {
      return true;
    }
    return projectionsRemaining.value <= 1;
  }

  String get redProjectionAlertMessage {
    if (!hasPlan) {
      return 'Buy a plan to unlock projections';
    }
    if (isPlanExpired.value) {
      return 'Plan expired. Buy or renew a plan';
    }
    if (projectionsRemaining.value <= 0) {
      return 'No projections left. Buy a plan';
    }
    if (isExpiryInWarningWindow) {
      if (cycleDaysLeft.value <= 0) {
        return 'Plan expires today. Renew or upgrade your plan now';
      }
      if (cycleDaysLeft.value == 1) {
        return 'Plan expires in 1 day. Renew or upgrade your plan soon';
      }
      return 'Plan expires in ${cycleDaysLeft.value} days. Renew or upgrade your plan soon';
    }
    return 'Only 1 projection left. Buy or upgrade your plan soon';
  }

  String get expiryLabel {
    if (!hasPlan) {
      return 'Plan required for projections';
    }
    if (isPlanExpired.value) {
      return 'Plan expired';
    }

    final int days = cycleDaysLeft.value;
    if (days <= 0) {
      return 'Expires today';
    }
    if (days == 1) {
      return 'Expires in 1 day';
    }
    return 'Expires in $days days';
  }

  String get compactExpiryCountdownLabel {
    if (!hasPlan || cycleExpiresAt.value == null) {
      return '--';
    }
    if (isPlanExpired.value) {
      return 'EXPIRED';
    }

    final int days = cycleDaysLeft.value;
    if (days <= 0) {
      return 'TODAY';
    }
    if (days == 1) {
      return '1 DAY';
    }
    return '$days DAYS';
  }

  bool isFeatureLocked(UserPlanFeature feature) {
    if (_isAlwaysAvailable(feature)) {
      return false;
    }
    if (!hasPlan) {
      return true;
    }
    if (isPlanExpired.value) {
      return true;
    }
    if (_isAllowedWithZeroCredits(feature)) {
      return false;
    }
    if (projectionLimit.value <= 0) {
      return true;
    }
    return projectionsRemaining.value <= 0;
  }

  String lockMessage(UserPlanFeature feature) {
    if (_isAlwaysAvailable(feature)) {
      return '';
    }
    if (!hasPlan) {
      return '${feature.title} is locked for guest users. Buy a plan to continue.';
    }
    if (isPlanExpired.value) {
      return 'Your $activePlanName plan has expired. Please upgrade to continue.';
    }
    if (_isAllowedWithZeroCredits(feature)) {
      return '';
    }

    final int limit = projectionLimit.value;
    if (limit <= 0 || projectionsRemaining.value <= 0) {
      return 'Projection credit finished. Upgrade your plan to unlock ${feature.title}.';
    }
    return '';
  }

  Future<void> refreshIfNeeded({bool force = false}) async {
    if (_isRefreshing) {
      return;
    }

    if (!force && _lastRefreshedAt != null) {
      final Duration sinceLast = DateTime.now().difference(_lastRefreshedAt!);
      if (sinceLast < _refreshWindow) {
        return;
      }
    }

    _isRefreshing = true;
    final bool firstLoad = !hasResolvedSnapshot.value;
    if (firstLoad) {
      isLoading.value = true;
    }

    try {
      await _resolvePlanAndUsage();
    } finally {
      isLoading.value = false;
      hasResolvedSnapshot.value = true;
      _lastRefreshedAt = DateTime.now();
      _isRefreshing = false;
    }
  }

  Future<void> refresh({bool force = false}) async {
    await refreshIfNeeded(force: force);
  }

  Future<bool> ensureAccess(
    UserPlanFeature feature, {
    bool showMessage = true,
    bool openUpgrade = true,
    bool forceRefresh = false,
  }) async {
    if (_isAlwaysAvailable(feature)) {
      return true;
    }

    await refreshIfNeeded(force: forceRefresh);
    final bool locked = isFeatureLocked(feature);
    if (!locked) {
      return true;
    }

    if (showMessage) {
      EasyLoading.showInfo(
        lockMessage(feature),
        duration: const Duration(seconds: 2),
      );
    }
    if (openUpgrade) {
      _openUpgradeScreen();
    }
    return false;
  }

  void registerProjectionGeneration() {
    if (!hasPlan || projectionLimit.value <= 0) {
      return;
    }

    final int updatedUsed = projectionsUsed.value + 1;
    projectionsUsed.value = updatedUsed;
    projectionsRemaining.value =
        math.max(projectionLimit.value - updatedUsed, 0);
  }

  bool _isAlwaysAvailable(UserPlanFeature feature) {
    return feature == UserPlanFeature.dashboard ||
        feature == UserPlanFeature.settings;
  }

  bool _isAllowedWithZeroCredits(UserPlanFeature feature) {
    return feature == UserPlanFeature.assignedPrograms ||
        feature == UserPlanFeature.scheduleReminders;
  }

  void _openUpgradeScreen() {
    if (Get.currentRoute == AppRoute.getuserSubscriptionBilling()) {
      return;
    }
    Get.toNamed(AppRoute.getuserSubscriptionBilling());
  }

  Future<void> _resolvePlanAndUsage() async {
    final int? storedPlanId = _storedPlanId;
    if (storedPlanId == null) {
      _applyGuestState();
      return;
    }

    PlanDetails? details;
    try {
      _planService.clearCachedPlan();
      details = await _planService.fetchCurrentUserPlan(forceRefresh: true);
    } catch (_) {
      details = null;
    }

    details ??= _fallbackPlanDetails(storedPlanId);
    _activePlanId = details.id > 0 ? details.id : storedPlanId;
    activePlan.value = details;

    final int projectionCap = details.projectionLimit > 0
        ? details.projectionLimit
        : _fallbackProjectionLimit(_activePlanId);
    projectionLimit.value = projectionCap;

    final _ProjectionLimitStatus? limitStatus =
        await _fetchProjectionLimitStatus();
    if (limitStatus != null) {
      final DateTime? expiresAt = limitStatus.expiredAt;
      cycleTotalDays.value = 0;
      cycleExpiresAt.value = expiresAt;
      isPlanExpired.value = _hasExpired(expiresAt);
      cycleDaysLeft.value = _calculateDaysLeft(expiresAt);

      final int effectiveCap =
          projectionCap > 0 ? projectionCap : limitStatus.projectionLimit;
      final int remaining = limitStatus.projectionLimit
          .clamp(0, effectiveCap <= 0 ? 0 : effectiveCap)
          .toInt();

      projectionsRemaining.value = isPlanExpired.value ? 0 : remaining;
      projectionsUsed.value = effectiveCap > 0
          ? math.max(effectiveCap - projectionsRemaining.value, 0)
          : 0;
      return;
    }

    final int totalDays = _resolveCycleDays(details);
    cycleTotalDays.value = totalDays;

    DateTime? activatedAt = StorageService.planActivatedAt;
    if (activatedAt == null) {
      activatedAt = DateTime.now();
      await StorageService.savePlanActivatedAt(activatedAt);
    }

    DateTime? expiresAt;
    if (totalDays > 0) {
      expiresAt = activatedAt.add(Duration(days: totalDays));
    }

    cycleExpiresAt.value = expiresAt;
    isPlanExpired.value = _hasExpired(expiresAt);
    cycleDaysLeft.value = _calculateDaysLeft(expiresAt);

    final int usedCount = await _fetchUsedProjectionCount(
      cycleStart: activatedAt,
      cycleEnd: expiresAt,
    );
    projectionsUsed.value = usedCount;

    if (isPlanExpired.value) {
      projectionsRemaining.value = 0;
      return;
    }

    if (projectionCap <= 0) {
      projectionsRemaining.value = 0;
      return;
    }

    projectionsRemaining.value = math.max(projectionCap - usedCount, 0);
  }

  int _calculateDaysLeft(DateTime? expiresAt) {
    if (expiresAt == null) {
      return 0;
    }
    final Duration diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) {
      return 0;
    }
    return (diff.inMinutes / (60 * 24)).ceil().clamp(0, 9999);
  }

  bool _hasExpired(DateTime? expiresAt) {
    if (expiresAt == null) {
      return false;
    }
    return !DateTime.now().isBefore(expiresAt);
  }

  Future<int> _fetchUsedProjectionCount({
    required DateTime cycleStart,
    required DateTime? cycleEnd,
  }) async {
    final String? authToken = _authorizationToken;
    if (authToken == null) {
      return 0;
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.myProjectionGallery,
      token: authToken,
      timeoutSeconds: 60,
    );
    if (!response.isSuccess) {
      return projectionsUsed.value;
    }

    final ProjectionGalleryResponse? gallery =
        ProjectionGalleryResponse.fromMap(
      _asStringKeyedMap(response.responseData),
    );
    if (gallery == null) {
      return projectionsUsed.value;
    }

    final List<CombinedProjectionApiResponse> projections = gallery.projections;
    if (projections.isEmpty) {
      return 0;
    }

    if (cycleEnd == null) {
      final int fallbackCount =
          gallery.totalCount > 0 ? gallery.totalCount : projections.length;
      return fallbackCount.clamp(0, 10000);
    }

    int count = 0;
    for (final CombinedProjectionApiResponse item in projections) {
      final DateTime? createdAt = DateTime.tryParse(item.createdAt)?.toLocal();
      if (createdAt == null) {
        count += 1;
        continue;
      }
      if (!createdAt.isBefore(cycleStart) && createdAt.isBefore(cycleEnd)) {
        count += 1;
      }
    }

    return count.clamp(0, 10000);
  }

  Future<_ProjectionLimitStatus?> _fetchProjectionLimitStatus() async {
    final String? authToken = _authorizationToken;
    if (authToken == null) {
      return null;
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.projectionLimit,
      token: authToken,
      timeoutSeconds: 60,
    );
    if (!response.isSuccess) {
      return null;
    }

    final Map<String, dynamic>? root = _asStringKeyedMap(response.responseData);
    if (root == null) {
      return null;
    }

    final bool success = root['success'] == true ||
        root['success']?.toString().toLowerCase() == 'true';
    if (!success) {
      return null;
    }

    final int remaining = _toInt(root['projection_limit']);
    final DateTime? expiredAt = DateTime.tryParse(
      (root['expired_at'] ?? '').toString().trim(),
    )?.toLocal();

    return _ProjectionLimitStatus(
      projectionLimit: remaining < 0 ? 0 : remaining,
      expiredAt: expiredAt,
    );
  }

  void _applyGuestState() {
    _activePlanId = null;
    activePlan.value = null;
    projectionLimit.value = 0;
    projectionsUsed.value = 0;
    projectionsRemaining.value = 0;
    cycleTotalDays.value = 0;
    cycleDaysLeft.value = 0;
    cycleExpiresAt.value = null;
    isPlanExpired.value = false;
  }

  int? get _storedPlanId {
    final String raw = (StorageService.planId ?? '').trim();
    if (raw.isEmpty || raw == 'null' || raw == '0') {
      return null;
    }
    return int.tryParse(raw);
  }

  int _resolveCycleDays(PlanDetails details) {
    if (details.duration != null && details.duration! > 0) {
      return details.duration!;
    }

    switch (details.billingCycle) {
      case 'monthly':
      case 'month':
        return 30;
      case 'yearly':
      case 'annual':
      case 'year':
        return 365;
      case 'days':
        return details.duration ?? 7;
      default:
        return 30;
    }
  }

  int _fallbackProjectionLimit(int? planId) {
    switch (planId) {
      case 1:
        return 1;
      case 2:
        return 2;
      case 3:
        return 4;
      default:
        return 0;
    }
  }

  PlanDetails _fallbackPlanDetails(int planId) {
    final String nameFromStorage = (StorageService.planName ?? '').trim();
    final String planName = nameFromStorage.isNotEmpty
        ? nameFromStorage
        : _fallbackPlanName(planId);
    final int durationFromStorage = StorageService.planDuration;
    final int duration =
        durationFromStorage > 0 ? durationFromStorage : (planId == 1 ? 7 : 30);

    return PlanDetails(
      id: planId,
      name: planName,
      planType: 'individual',
      billingCycle: planId == 1 ? 'days' : 'monthly',
      status: true,
      price: planId == 1 ? '0.00' : '',
      duration: duration,
      projectionLimit: _fallbackProjectionLimit(planId),
    );
  }

  String _fallbackPlanName(int planId) {
    switch (planId) {
      case 1:
        return 'Free Trial';
      case 2:
        return 'Plus';
      case 3:
        return 'Premium';
      default:
        return 'Active Plan';
    }
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse((value ?? '').toString().trim()) ?? 0;
  }

  String? get _authorizationToken {
    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) {
      return null;
    }
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
      );
    }
    return null;
  }
}

class _ProjectionLimitStatus {
  const _ProjectionLimitStatus({
    required this.projectionLimit,
    required this.expiredAt,
  });

  final int projectionLimit;
  final DateTime? expiredAt;
}
