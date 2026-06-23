import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/plan_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

enum ProfessionalPlanFeature {
  trainerDashboard,
  trainerClients,
  trainerPrograms,
  trainerMessages,
  trainerCalendar,
  supplierDashboard,
  supplierProducts,
  supplierAddProduct,
  supplierClients,
  settings,
  profile,
  notifications,
}

extension ProfessionalPlanFeatureLabel on ProfessionalPlanFeature {
  String get title {
    switch (this) {
      case ProfessionalPlanFeature.trainerDashboard:
        return 'Overview';
      case ProfessionalPlanFeature.trainerClients:
        return 'Clients';
      case ProfessionalPlanFeature.trainerPrograms:
        return 'Programs';
      case ProfessionalPlanFeature.trainerMessages:
        return 'Messages';
      case ProfessionalPlanFeature.trainerCalendar:
        return 'Calendar';
      case ProfessionalPlanFeature.supplierDashboard:
        return 'Dashboard';
      case ProfessionalPlanFeature.supplierProducts:
        return 'Products';
      case ProfessionalPlanFeature.supplierAddProduct:
        return 'Add Product';
      case ProfessionalPlanFeature.supplierClients:
        return 'Client Hub';
      case ProfessionalPlanFeature.settings:
        return 'Settings';
      case ProfessionalPlanFeature.profile:
        return 'Profile';
      case ProfessionalPlanFeature.notifications:
        return 'Notifications';
    }
  }
}

class ProfessionalPlanAccessController extends GetxController {
  ProfessionalPlanAccessController({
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
  final RxInt cycleTotalDays = 0.obs;
  final RxInt cycleDaysLeft = 0.obs;
  final Rxn<DateTime> cycleExpiresAt = Rxn<DateTime>();
  final RxBool isPlanExpired = false.obs;
  final RxInt projectionLimit = 0.obs;
  final RxInt projectionsRemaining = 0.obs;
  final RxBool hasUnlimitedProjectionCredits = false.obs;
  final RxInt memberLimit = 0.obs;
  final RxSet<ProfessionalPlanFeature> unlockedFeatures =
      <ProfessionalPlanFeature>{}.obs;

  DateTime? _lastRefreshedAt;
  bool _isRefreshing = false;
  int? _activePlanId;

  static ProfessionalPlanAccessController ensureRegistered() {
    if (Get.isRegistered<ProfessionalPlanAccessController>()) {
      return Get.find<ProfessionalPlanAccessController>();
    }
    return Get.put(ProfessionalPlanAccessController(), permanent: true);
  }

  @override
  void onInit() {
    super.onInit();
    refreshIfNeeded(force: true);
  }

  bool get isSupplierAccount {
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    return profession == 'supplement_supplier';
  }

  bool get isTrainerAccount {
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    return profession == 'trainer_coach' || profession == 'nutritionist';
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
    return isSupplierAccount ? 'Supplier' : 'Professional';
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
    return 3;
  }

  bool get isExpiryInWarningWindow {
    if (!hasPlan || isPlanExpired.value || cycleExpiresAt.value == null) {
      return false;
    }
    return cycleDaysLeft.value <= expiryWarningThresholdDays;
  }

  String get compactProjectionCreditsLabel {
    if (!hasPlan) {
      return '--';
    }
    if (hasUnlimitedProjectionCredits.value) {
      return 'UNLTD';
    }
    final int visibleCredits = projectionsRemaining.value > 0
        ? projectionsRemaining.value
        : projectionLimit.value;
    if (visibleCredits <= 0) {
      return '--';
    }
    return visibleCredits.clamp(0, 9999).toString();
  }

  int? get statusCreditsCount {
    if (!hasPlan) {
      return null;
    }
    if (hasUnlimitedProjectionCredits.value) {
      return 9999;
    }
    final int visibleCredits = projectionsRemaining.value > 0
        ? projectionsRemaining.value
        : projectionLimit.value;
    if (visibleCredits <= 0) {
      return null;
    }
    return visibleCredits.clamp(0, 9999);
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

  String get subscriptionSummary {
    if (!hasPlan) {
      return 'Manage your plan, billing, and access';
    }
    final String expiry = compactExpiryCountdownLabel;
    if (expiry == '--') {
      return activePlanName;
    }
    return '$activePlanName • $expiry';
  }

  bool isFeatureLocked(ProfessionalPlanFeature feature) {
    if (_isAlwaysAvailable(feature)) {
      return false;
    }
    if (!hasPlan || isPlanExpired.value || cycleDaysLeft.value <= 0) {
      return true;
    }
    return !unlockedFeatures.contains(feature);
  }

  String lockMessage(ProfessionalPlanFeature feature) {
    if (_isAlwaysAvailable(feature)) {
      return '';
    }
    if (!hasPlan) {
      return '${feature.title} is locked until you choose a professional plan.';
    }
    if (isPlanExpired.value) {
      return 'Your $activePlanName plan has expired. Renew or upgrade to continue.';
    }

    final String planName = activePlanName;
    return '$planName does not include ${feature.title.toLowerCase()}. Choose a professional plan that includes this workspace to continue.';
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
      await _resolvePlanSnapshot();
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
    ProfessionalPlanFeature feature, {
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
      openUpgradeScreen();
    }
    return false;
  }

  void openUpgradeScreen() {
    final String targetRoute = isSupplierAccount
        ? AppRoute.getSupplierSubscriptionBilling()
        : AppRoute.getTrainerSubscriptionBilling();
    if (Get.currentRoute == targetRoute) {
      return;
    }
    Get.toNamed(targetRoute);
  }

  Future<void> _resolvePlanSnapshot() async {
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

    final _ProfessionalPlanCapability capability = _resolveCapability(details);
    unlockedFeatures.assignAll(capability.unlockedFeatures);
    hasUnlimitedProjectionCredits.value = capability.unlimitedProjectionCredits;
    projectionLimit.value = capability.projectionLimit;

    final _PlanLimitStatus? limitStatus = await _fetchPlanLimitStatus();
    if (limitStatus != null) {
      cycleTotalDays.value = 0;
      cycleExpiresAt.value = limitStatus.expiredAt;
      isPlanExpired.value = _hasExpired(limitStatus.expiredAt);
      cycleDaysLeft.value = _calculateDaysLeft(limitStatus.expiredAt);
      memberLimit.value = limitStatus.memberLimit;

      if (hasUnlimitedProjectionCredits.value) {
        projectionsRemaining.value = 9999;
      } else {
        final int remaining = limitStatus.remaining;
        final int effectiveLimit =
            projectionLimit.value > 0 ? projectionLimit.value : remaining;
        if (projectionLimit.value <= 0 && remaining > 0) {
          projectionLimit.value = remaining;
        }
        projectionsRemaining.value = isPlanExpired.value
            ? 0
            : remaining
                .clamp(0, effectiveLimit <= 0 ? remaining : effectiveLimit)
                .toInt();
      }
      return;
    }

    memberLimit.value = details.memberLimit ?? 0;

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

    if (hasUnlimitedProjectionCredits.value) {
      projectionsRemaining.value = isPlanExpired.value ? 0 : 9999;
      return;
    }

    if (projectionLimit.value <= 0 || isPlanExpired.value) {
      projectionsRemaining.value = 0;
      return;
    }

    projectionsRemaining.value = projectionLimit.value;
  }

  _ProfessionalPlanCapability _resolveCapability(PlanDetails details) {
    final String normalizedName = details.name.trim().toLowerCase();
    final String featureText = details.features.join(' ').trim().toLowerCase();
    final bool isEnterprise = normalizedName.contains('enterprise') ||
        details.billingCycle.trim().toLowerCase() == 'custom';
    final bool isSupplierTools = normalizedName.contains('supplement shops') ||
        featureText.contains('shop tools') ||
        featureText.contains('product recommendations') ||
        featureText.contains('products');
    final bool isSupportListingOnly =
        normalizedName.contains('professional support') ||
            featureText.contains('basic listing package only');
    final bool isTrainerTier = normalizedName.contains('tier') ||
        details.projectionLimit > 0 ||
        featureText.contains('client progress tracking') ||
        featureText.contains('analytics dashboard') ||
        featureText.contains('body visualization');

    final Set<ProfessionalPlanFeature> features = <ProfessionalPlanFeature>{
      ProfessionalPlanFeature.settings,
      ProfessionalPlanFeature.profile,
      ProfessionalPlanFeature.notifications,
    };

    int projectionAllowance = details.projectionLimit;
    bool unlimitedProjectionCredits = false;

    if (isEnterprise) {
      unlimitedProjectionCredits = true;
      features.addAll(_allProfessionalWorkspaceFeatures);
      return _ProfessionalPlanCapability(
        unlockedFeatures: features,
        projectionLimit: projectionAllowance,
        unlimitedProjectionCredits: unlimitedProjectionCredits,
      );
    }

    if (isSupplierTools) {
      features.addAll(_supplierWorkspaceFeatures);
      projectionAllowance = 0;
    }

    if (isSupportListingOnly) {
      features.add(ProfessionalPlanFeature.trainerMessages);
      projectionAllowance = 0;
    }

    if (isTrainerTier) {
      features.addAll(_allProfessionalWorkspaceFeatures);
    }

    return _ProfessionalPlanCapability(
      unlockedFeatures: features,
      projectionLimit: projectionAllowance,
      unlimitedProjectionCredits: unlimitedProjectionCredits,
    );
  }

  static const Set<ProfessionalPlanFeature> _trainerWorkspaceFeatures =
      <ProfessionalPlanFeature>{
    ProfessionalPlanFeature.trainerDashboard,
    ProfessionalPlanFeature.trainerClients,
    ProfessionalPlanFeature.trainerPrograms,
    ProfessionalPlanFeature.trainerMessages,
    ProfessionalPlanFeature.trainerCalendar,
  };

  static const Set<ProfessionalPlanFeature> _supplierWorkspaceFeatures =
      <ProfessionalPlanFeature>{
    ProfessionalPlanFeature.supplierDashboard,
    ProfessionalPlanFeature.supplierProducts,
    ProfessionalPlanFeature.supplierAddProduct,
    ProfessionalPlanFeature.supplierClients,
  };

  static const Set<ProfessionalPlanFeature> _allProfessionalWorkspaceFeatures =
      <ProfessionalPlanFeature>{
    ..._trainerWorkspaceFeatures,
    ..._supplierWorkspaceFeatures,
  };

  Future<_PlanLimitStatus?> _fetchPlanLimitStatus() async {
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
    final int members = _toInt(
      root['member_limit'] ??
          root['member'] ??
          root['members'] ??
          root['member_count'],
    );

    return _PlanLimitStatus(
      remaining: remaining < 0 ? 0 : remaining,
      expiredAt: expiredAt,
      memberLimit: members,
    );
  }

  bool _isAlwaysAvailable(ProfessionalPlanFeature feature) {
    return feature == ProfessionalPlanFeature.settings ||
        feature == ProfessionalPlanFeature.profile ||
        feature == ProfessionalPlanFeature.notifications ||
        feature == ProfessionalPlanFeature.trainerDashboard ||
        feature == ProfessionalPlanFeature.supplierDashboard;
  }

  void _applyGuestState() {
    _activePlanId = null;
    activePlan.value = null;
    cycleTotalDays.value = 0;
    cycleDaysLeft.value = 0;
    cycleExpiresAt.value = null;
    isPlanExpired.value = false;
    projectionLimit.value = 0;
    projectionsRemaining.value = 0;
    hasUnlimitedProjectionCredits.value = false;
    memberLimit.value = 0;
    unlockedFeatures.assignAll(<ProfessionalPlanFeature>{
      ProfessionalPlanFeature.settings,
      ProfessionalPlanFeature.profile,
      ProfessionalPlanFeature.notifications,
    });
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

    switch (details.billingCycle.trim().toLowerCase()) {
      case 'monthly':
      case 'month':
        return 30;
      case 'half_annual':
      case 'half-yearly':
      case 'semi_annual':
      case 'semiannual':
        return 182;
      case 'yearly':
      case 'annual':
      case 'year':
        return 365;
      case 'days':
        return details.duration ?? 7;
      default:
        return StorageService.planDuration > 0
            ? StorageService.planDuration
            : 30;
    }
  }

  PlanDetails _fallbackPlanDetails(int planId) {
    final String nameFromStorage = (StorageService.planName ?? '').trim();
    final String planName =
        nameFromStorage.isNotEmpty ? nameFromStorage : 'Active Plan';
    final int durationFromStorage = StorageService.planDuration;

    return PlanDetails(
      id: planId,
      name: planName,
      planType: 'professional',
      billingCycle: durationFromStorage >= 180 ? 'half_annual' : 'monthly',
      status: true,
      price: '',
      duration: durationFromStorage > 0 ? durationFromStorage : null,
      projectionLimit: 0,
    );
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

class _PlanLimitStatus {
  const _PlanLimitStatus({
    required this.remaining,
    required this.expiredAt,
    this.memberLimit = 0,
  });

  final int remaining;
  final DateTime? expiredAt;
  final int memberLimit;
}

class _ProfessionalPlanCapability {
  const _ProfessionalPlanCapability({
    required this.unlockedFeatures,
    required this.projectionLimit,
    required this.unlimitedProjectionCredits,
  });

  final Set<ProfessionalPlanFeature> unlockedFeatures;
  final int projectionLimit;
  final bool unlimitedProjectionCredits;
}
