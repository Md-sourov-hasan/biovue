import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/common/widgets/contact_sales_dialog.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/plan_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/logging/logger.dart';
import 'package:biovue/features/User/presentation/settings/models/user_payment_history_models.dart';
import 'package:biovue/features/User/presentation/settings/presentation/payment_history_screen.dart';
import 'package:biovue/features/checkouut/controller/checkout_webview_controller.dart';
import 'package:biovue/features/checkouut/screen/checkout_webview.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ProfessionalSubscriptionPlan {
  const ProfessionalSubscriptionPlan({
    required this.id,
    required this.name,
    required this.planType,
    required this.billingCycle,
    required this.price,
    required this.status,
    this.memberLimit,
    this.duration,
    this.projectionLimit = 0,
    this.features = const <String>[],
  });

  final int id;
  final String name;
  final String planType;
  final String billingCycle;
  final String price;
  final bool status;
  final int? memberLimit;
  final int? duration;
  final int projectionLimit;
  final List<String> features;

  bool get isCustom =>
      normalizedBillingCycle == 'custom' ||
      name.trim().toLowerCase() == 'enterprise';

  bool get isFree {
    final double? parsedPrice = double.tryParse(price);
    return !isCustom && (parsedPrice ?? 0) <= 0;
  }

  String get normalizedBillingCycle {
    final String normalized = billingCycle.trim().toLowerCase();
    if (normalized == 'annual' ||
        normalized == 'annually' ||
        normalized == 'year') {
      return 'yearly';
    }
    if (normalized == 'month') {
      return 'monthly';
    }
    if (normalized == 'half_annual' ||
        normalized == 'half-yearly' ||
        normalized == 'semi_annual' ||
        normalized == 'semiannual') {
      return 'half_annual';
    }
    return normalized;
  }

  bool get isSupportListingPlan =>
      name.trim().toLowerCase().contains('professional support');

  bool get isSupplierShopPlan =>
      name.trim().toLowerCase().contains('supplement shops');

  bool get isTrainerTier =>
      name.trim().toLowerCase().contains('tier') || projectionLimit > 0;

  String get displayPrice {
    if (isCustom) return 'Custom';
    return '\$${_normalizePrice(price)}';
  }

  String getDisplayPriceForCycle(String cycle) {
    if (isCustom) return 'Custom';
    if (cycle == 'yearly' && (normalizedBillingCycle == 'monthly' || normalizedBillingCycle == 'half_annual')) {
      final double monthlyPrice = double.tryParse(price) ?? 0.0;
      final double yearlyPrice = monthlyPrice * 12 * 0.90;
      return '\$${_normalizePrice(yearlyPrice.toString())}';
    }
    return displayPrice;
  }

  String get displayPeriod {
    if (isCustom) return '';
    switch (normalizedBillingCycle) {
      case 'yearly':
        return '/Year';
      case 'monthly':
        return '/Month';
      case 'half_annual':
        return '/Month';
      case 'days':
        return duration != null ? 'for $duration days' : '';
      default:
        return normalizedBillingCycle.isEmpty ? '' : '/$normalizedBillingCycle';
    }
  }

  String getDisplayPeriodForCycle(String cycle) {
    if (isCustom) return '';
    if (cycle == 'yearly' && (normalizedBillingCycle == 'monthly' || normalizedBillingCycle == 'half_annual')) {
      return '/Year';
    }
    return displayPeriod;
  }

  String get subtitle {
    if (memberLimit != null && memberLimit! > 0) {
      return 'Up to $memberLimit clients';
    }
    if (isSupplierShopPlan) {
      return 'Business listing + shop tools';
    }
    if (isSupportListingPlan) {
      return 'Visibility and inquiry access';
    }
    if (isCustom) {
      return 'Unlimited client accounts';
    }
    return 'Professional access';
  }

  String get trailingNote {
    if (normalizedBillingCycle == 'half_annual') {
      return '6 month minimum commitment required';
    }
    if (features.isNotEmpty) {
      return features.first;
    }
    return subtitle;
  }

  String get actionLabel {
    if (isCustom) {
      return 'Contact Sales';
    }
    if (isSupportListingPlan) {
      return 'Choose Support';
    }
    if (isSupplierShopPlan) {
      return 'Choose Shop Plan';
    }
    return 'Choose Plan';
  }

  factory ProfessionalSubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return ProfessionalSubscriptionPlan(
      id: _toInt(json['id'] ?? json['plan_id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      planType: (json['plan_type'] ?? '').toString().trim().toLowerCase(),
      billingCycle:
          (json['billing_cycle'] ?? '').toString().trim().toLowerCase(),
      price: (json['price'] ?? '0').toString(),
      status: _toBool(json['status']),
      memberLimit: _toInt(json['member_limit']),
      duration: _toInt(json['duration']),
      projectionLimit: _toInt(json['projection_limit']) ?? 0,
      features: _toStringList(json['features']),
    );
  }

  factory ProfessionalSubscriptionPlan.fromPlanDetails(PlanDetails details) {
    return ProfessionalSubscriptionPlan(
      id: details.id,
      name: details.name,
      planType: details.planType,
      billingCycle: details.billingCycle,
      price: details.price,
      status: details.status,
      memberLimit: details.memberLimit,
      duration: details.duration,
      projectionLimit: details.projectionLimit,
      features: details.features,
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is num) return value == 1;
    final String normalized = value.toString().trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'active';
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((dynamic item) => item.toString()).toList();
    }
    return const <String>[];
  }

  static String _normalizePrice(String raw) {
    final double? value = double.tryParse(raw);
    if (value == null) return raw;
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}

class ProfessionalSubscriptionBillingController extends GetxController {
  ProfessionalSubscriptionBillingController({
    NetworkCaller? networkCaller,
    PlanService? planService,
  })  : _networkCaller = networkCaller ?? NetworkCaller(),
        _planService = planService ?? PlanService();

  final NetworkCaller _networkCaller;
  final PlanService _planService;

  final RxBool isInitialLoading = true.obs;
  final RxString loadError = ''.obs;
  final RxList<ProfessionalSubscriptionPlan> professionalPlans =
      <ProfessionalSubscriptionPlan>[].obs;
  final RxnInt selectedPlanId = RxnInt();
  final RxnInt currentPlanId = RxnInt();
  final Rxn<ProfessionalSubscriptionPlan> currentPlan =
      Rxn<ProfessionalSubscriptionPlan>();
  final RxnInt processingPlanId = RxnInt();
  final RxBool isCancellingPlan = false.obs;
  final RxBool isLoadingPaymentHistory = false.obs;
  final RxString selectedBillingCycle = 'monthly'.obs;

  bool _didChangeSubscription = false;

  bool get isSupplierRole {
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    return profession == 'supplement_supplier';
  }

  bool get isTrainerRole => !isSupplierRole;

  String get backLabel =>
      isSupplierRole ? 'Back to Profile' : 'Back to Settings';

  String get pageTitle => 'Professional Plan';

  String get pageSubtitle =>
      'Choose the plan that fits your professional workflow, from visibility access to shop tools, growth tiers, or enterprise support.';

  String get sectionTitle => 'Available Professional Plans';

  String get billingHint =>
      'Support listing stays month-to-month. Supplement Shops unlock business tools, and Tier 1-3 plans unlock the full professional workspace with projections.';

  List<String> get billingCycles => const <String>['monthly', 'yearly'];

  bool get showBillingChooser => true;

  String get selectedBillingCycleLabel =>
      displayBillingChipLabel(selectedBillingCycle.value);

  List<ProfessionalSubscriptionPlan> get visiblePlans {
    final String currentBilling = selectedBillingCycle.value;
    return professionalPlans.where((ProfessionalSubscriptionPlan plan) {
      if (!_isPlanVisibleForCurrentRole(plan)) return false;
      if (currentBilling == 'monthly') {
        return plan.normalizedBillingCycle == 'monthly' ||
            plan.normalizedBillingCycle == 'half_annual' ||
            plan.isCustom;
      }
      return plan.normalizedBillingCycle == currentBilling ||
          plan.isCustom ||
          (plan.normalizedBillingCycle == 'monthly' && !plan.isFree && !plan.isCustom) ||
          (plan.normalizedBillingCycle == 'half_annual' && !plan.isFree && !plan.isCustom);
    }).toList(growable: false);
  }

  String get emptyPlansTitle =>
      'No ${selectedBillingCycleLabel.toLowerCase()} plans available yet.';

  String get emptyPlansSubtitle =>
      'We could not find any active professional ${selectedBillingCycleLabel.toLowerCase()} subscriptions right now.';

  ProfessionalSubscriptionPlan? get selectedPlan {
    final int? id = selectedPlanId.value;
    if (id == null) return null;
    for (final ProfessionalSubscriptionPlan plan in professionalPlans) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  String get currentPlanLabel =>
      currentPlan.value == null ? 'Plan Status' : 'Current Plan';

  String get currentBillingLabel {
    final ProfessionalSubscriptionPlan? plan = currentPlan.value;
    if (plan == null) {
      return 'No Active Subscription';
    }

    final int duration = StorageService.planDuration;
    if ((plan.normalizedBillingCycle == 'monthly' || plan.normalizedBillingCycle == 'half_annual') && duration == 365) {
      return 'Annual Billing';
    }

    switch (plan.normalizedBillingCycle) {
      case 'half_annual':
        return '6 Month Commitment';
      case 'monthly':
        return 'Monthly Billing';
      case 'yearly':
        return 'Annual Billing';
      case 'custom':
        return 'Custom Billing';
      default:
        return 'Professional Billing';
    }
  }

  String get currentPlanName => currentPlan.value?.name ?? 'Choose a Plan';

  String get statusLabel =>
      currentPlan.value == null ? '• No Active Plan' : '• Active';

  String get summaryFootnote {
    final ProfessionalSubscriptionPlan? plan = currentPlan.value;
    if (plan == null) {
      return 'Pick a professional plan to unlock the workspace and tools that fit your role.';
    }
    return plan.trailingNote;
  }

  String get summarySideLabel {
    final ProfessionalSubscriptionPlan? plan = currentPlan.value;
    if (plan == null) {
      return 'SELECT A PLAN';
    }
    if (plan.isCustom) {
      return 'ENTERPRISE';
    }
    if (plan.isSupportListingPlan) {
      return 'LISTING ACCESS';
    }
    if (plan.isSupplierShopPlan) {
      return 'SHOP TOOLS';
    }
    if (plan.memberLimit != null && plan.memberLimit! > 0) {
      return 'UP TO ${plan.memberLimit} CLIENTS';
    }
    return 'ACTIVE SUBSCRIPTION';
  }

  bool get canCancelSubscription => currentPlan.value != null;

  bool get isSelectedPlanActive {
    final ProfessionalSubscriptionPlan? plan = selectedPlan;
    if (plan == null) return false;
    if (plan.id != currentPlanId.value) return false;
    final int currentDuration = StorageService.planDuration;
    final String currentActiveCycle = (currentDuration == 365) ? 'yearly' : 'monthly';
    return currentActiveCycle == selectedBillingCycle.value;
  }

  String get confirmButtonLabel {
    final ProfessionalSubscriptionPlan? plan = selectedPlan;
    if (processingPlanId.value != null) {
      return 'Processing...';
    }
    if (plan == null) {
      return 'Choose a Plan';
    }
    if (isSelectedPlanActive) {
      return 'Current Plan Selected';
    }
    if (plan.isCustom) {
      return 'Contact Sales';
    }
    final String planName =
        plan.name.trim().isEmpty ? 'Plan' : plan.name.trim();
    if (currentPlanId.value != null) {
      return 'Switch to $planName';
    }
    return 'Choose $planName';
  }

  bool get isProcessingSelection => processingPlanId.value != null;

  bool isPlanHighlighted(int planId) {
    final int? selectedId = selectedPlanId.value;
    if (selectedId != null) {
      return selectedId == planId;
    }

    return currentPlanId.value == planId &&
        visiblePlans
            .any((ProfessionalSubscriptionPlan plan) => plan.id == planId);
  }

  @override
  void onInit() {
    super.onInit();
    loadSubscriptionData();
  }

  Future<void> loadSubscriptionData() async {
    isInitialLoading.value = true;
    loadError.value = '';
    currentPlanId.value = _storedPlanId;

    try {
      await _fetchProfessionalPlans();
      await _fetchCurrentPlan();
      _applyFallbackCurrentPlanFromList();
      _ensureValidBillingSelection();
      _ensureSelectedPlan();
    } catch (e) {
      loadError.value = _normalizeErrorMessage(e);
    } finally {
      isInitialLoading.value = false;
    }
  }

  void setBillingCycle(String cycle) {
    final String normalized = cycle.trim().toLowerCase();
    if (!billingCycles.contains(normalized)) return;
    selectedBillingCycle.value = normalized;

    final ProfessionalSubscriptionPlan? plan = selectedPlan;
    if (plan == null) {
      _ensureSelectedPlan();
      return;
    }
    if (!plan.isCustom && plan.normalizedBillingCycle != normalized) {
      _ensureSelectedPlan();
    }
  }

  String displayBillingChipLabel(String cycle) {
    switch (cycle) {
      case 'yearly':
        return 'Annual';
      case 'monthly':
        return 'Monthly';
      default:
        if (cycle.isEmpty) return '';
        return '${cycle[0].toUpperCase()}${cycle.substring(1)}';
    }
  }

  void _ensureValidBillingSelection() {
    final List<String> available = billingCycles;
    if (available.isNotEmpty &&
        !available.contains(selectedBillingCycle.value)) {
      selectedBillingCycle.value = available.first;
    }

    final ProfessionalSubscriptionPlan? plan = currentPlan.value;
    if (plan != null && !plan.isCustom) {
      final int duration = StorageService.planDuration;
      final String activeBillingCycle = (duration == 365) ? 'yearly' : 'monthly';
      if (available.contains(activeBillingCycle)) {
        selectedBillingCycle.value = activeBillingCycle;
      } else if (available.contains(plan.normalizedBillingCycle)) {
        selectedBillingCycle.value = plan.normalizedBillingCycle;
      }
    }
  }

  void selectPlan(int planId) {
    selectedPlanId.value = planId;
  }

  Future<void> confirmChanges() async {
    if (isProcessingSelection) return;

    final ProfessionalSubscriptionPlan? plan = selectedPlan;
    if (plan == null) {
      EasyLoading.showInfo(
        'Please select a professional plan first.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final int currentDuration = StorageService.planDuration;
    final String currentActiveCycle = (currentDuration == 365) ? 'yearly' : 'monthly';
    final bool isBillingCycleChanged = currentActiveCycle != selectedBillingCycle.value;

    if (plan.id == currentPlanId.value && !isBillingCycleChanged) {
      EasyLoading.showInfo(
        '${plan.name} is already your active plan.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    if (plan.isCustom) {
      await showContactSalesDialog(
        initialMessage: _buildContactSalesMessage(plan.name),
      );
      return;
    }

    final String? authToken = _authorizationToken;
    if (authToken == null) {
      EasyLoading.showError('Please log in again to manage your subscription.');
      return;
    }

    processingPlanId.value = plan.id;
    try {
      final response = await _networkCaller.postRequest(
        ApiEndpoints.subscribe,
        body: <String, dynamic>{
          'plan_id': plan.id,
          'billing': _resolveBillingForApi(selectedBillingCycle.value),
        },
        token: authToken,
        timeoutSeconds: 90,
      );

      if (!response.isSuccess) {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Unable to start subscription right now.',
        );
        return;
      }

      if (plan.isFree) {
        await _applyActivatedPlan(plan);
        return;
      }

      final String checkoutUrl = _extractCheckoutUrl(response.responseData);
      if (checkoutUrl.isEmpty) {
        EasyLoading.showError('Checkout URL missing. Please try again.');
        return;
      }

      final dynamic result =
          await Get.to(() => CheckoutWebView(url: checkoutUrl));
      if (result == CheckoutResult.success) {
        await _applyActivatedPlan(plan);
        return;
      }

      EasyLoading.showInfo(
        'Checkout was not completed.',
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      EasyLoading.showError(
        'Subscription failed: ${_normalizeErrorMessage(e)}',
      );
    } finally {
      processingPlanId.value = null;
    }
  }

  void backToPreviousScreen() {
    final String targetRoute =
        isSupplierRole ? AppRoute.getProfileSetting() : AppRoute.getsettings();
    if (Get.previousRoute == targetRoute) {
      Get.back(result: _didChangeSubscription);
      return;
    }
    Get.offAllNamed(targetRoute);
  }

  Future<void> cancelSubscription() async {
    if (isCancellingPlan.value) return;
    final ProfessionalSubscriptionPlan? plan = currentPlan.value;
    if (plan == null) {
      EasyLoading.showInfo(
        'There is no active subscription to cancel.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final String? authToken = _authorizationToken;
    if (authToken == null) {
      EasyLoading.showError('Please log in again to manage your subscription.');
      return;
    }

    isCancellingPlan.value = true;
    try {
      final Map<String, dynamic> cancelBody = _buildCancelRequestBody(plan);
      AppLoggerHelper.debug(
        'PROFESSIONAL_CANCEL_REQUEST: $cancelBody',
      );
      final response = await _networkCaller.postRequest(
        ApiEndpoints.paymentCancel,
        body: cancelBody,
        token: authToken,
      );
      AppLoggerHelper.debug(
        'PROFESSIONAL_CANCEL_RESPONSE: ${response.responseData}',
      );

      if (!response.isSuccess) {
        final String rawMessage =
            _extractResponseMessage(response.responseData) ??
                (response.errorMessage.isNotEmpty
                    ? response.errorMessage
                    : 'Unable to cancel your subscription right now.');
        final String friendlyMessage = _friendlyCancellationMessage(
          plan: plan,
          rawMessage: rawMessage,
        );
        if (_isCancellationWindowMessage(rawMessage)) {
          EasyLoading.showInfo(
            friendlyMessage,
            duration: const Duration(seconds: 3),
          );
        } else {
          EasyLoading.showError(friendlyMessage);
        }
        return;
      }

      final Map<String, dynamic>? root = _asStringMap(response.responseData);
      final String message =
          (root?['message'] ?? 'Subscription cancelled successfully.')
              .toString()
              .trim();

      await StorageService.clearPlanData();
      _planService.clearCachedPlan();
      ProfessionalPlanAccessController.ensureRegistered().refresh(force: true);
      currentPlan.value = null;
      currentPlanId.value = null;
      selectedPlanId.value = null;
      _didChangeSubscription = true;

      EasyLoading.showSuccess(
        message.isEmpty ? 'Subscription cancelled successfully.' : message,
        duration: const Duration(seconds: 2),
      );

      await loadSubscriptionData();
    } catch (e) {
      EasyLoading.showError(
        'Cancellation failed: ${_normalizeErrorMessage(e)}',
      );
    } finally {
      isCancellingPlan.value = false;
    }
  }

  Future<void> openPaymentHistory() async {
    if (isLoadingPaymentHistory.value) return;

    final String? authToken = _authorizationToken;
    if (authToken == null) {
      EasyLoading.showError('Please log in again to view payment history.');
      return;
    }

    isLoadingPaymentHistory.value = true;
    try {
      final UserPaymentHistoryResponse report =
          await _fetchPaymentHistoryReport(authToken);
      await Get.to<void>(
        () => UserPaymentHistoryScreen(
          report: report,
          onBack: () => Get.back(),
        ),
      );
    } catch (e) {
      EasyLoading.showError(_normalizeErrorMessage(e));
    } finally {
      isLoadingPaymentHistory.value = false;
    }
  }

  Future<void> _fetchProfessionalPlans() async {
    final response = await _networkCaller.getRequest(ApiEndpoints.pricePlans);
    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load plans',
      );
    }

    final List<dynamic> rawPlans = _extractPlanList(response.responseData);
    final List<ProfessionalSubscriptionPlan> plans =
        <ProfessionalSubscriptionPlan>[];
    for (final dynamic raw in rawPlans) {
      final Map<String, dynamic>? json = _asStringMap(raw);
      if (json == null) continue;

      final ProfessionalSubscriptionPlan plan =
          ProfessionalSubscriptionPlan.fromJson(json);
      if (!plan.status || plan.planType != 'professional' || plan.id == 0) {
        continue;
      }
      plans.add(plan);
    }

    plans
        .sort((ProfessionalSubscriptionPlan a, ProfessionalSubscriptionPlan b) {
      if (a.isCustom && !b.isCustom) return 1;
      if (!a.isCustom && b.isCustom) return -1;
      final double aPrice = double.tryParse(a.price) ?? 0;
      final double bPrice = double.tryParse(b.price) ?? 0;
      return aPrice.compareTo(bPrice);
    });

    professionalPlans.assignAll(plans);
  }

  bool _isPlanVisibleForCurrentRole(ProfessionalSubscriptionPlan plan) {
    return true;
  }

  Future<void> _fetchCurrentPlan() async {
    final int? storedPlanId = _storedPlanId;
    if (storedPlanId == null) {
      currentPlan.value = null;
      return;
    }

    currentPlanId.value = storedPlanId;

    try {
      _planService.clearCachedPlan();
      final PlanDetails? details = await _planService.fetchCurrentUserPlan(
        forceRefresh: true,
      );
      if (details == null) return;

      final ProfessionalSubscriptionPlan plan =
          ProfessionalSubscriptionPlan.fromPlanDetails(details);
      currentPlan.value = plan;
      currentPlanId.value = plan.id;
    } catch (_) {
      // Keep the screen usable even if the active-plan endpoint fails.
    }
  }

  void _applyFallbackCurrentPlanFromList() {
    if (currentPlan.value != null) {
      return;
    }
    final int? storedPlanId = currentPlanId.value;
    if (storedPlanId == null) {
      return;
    }
    for (final ProfessionalSubscriptionPlan plan in professionalPlans) {
      if (plan.id == storedPlanId) {
        currentPlan.value = plan;
        return;
      }
    }
  }

  void _ensureSelectedPlan() {
    final int? selectedId = selectedPlanId.value;
    if (selectedId != null &&
        visiblePlans.any(
            (ProfessionalSubscriptionPlan plan) => plan.id == selectedId)) {
      return;
    }

    final int? activeId = currentPlanId.value;
    if (activeId != null) {
      for (final ProfessionalSubscriptionPlan plan in visiblePlans) {
        if (plan.id == activeId) {
          selectedPlanId.value = activeId;
          return;
        }
      }
    }

    selectedPlanId.value = visiblePlans.isEmpty ? null : visiblePlans.first.id;
  }

  Future<void> _applyActivatedPlan(ProfessionalSubscriptionPlan plan) async {
    await StorageService.clearPendingPlan();
    await StorageService.savePlanData(
      planId: plan.id.toString(),
      planName: plan.name,
      planDuration: _resolvePlanDuration(plan),
    );
    _planService.clearCachedPlan();
    await ProfessionalPlanAccessController.ensureRegistered()
        .refresh(force: true);

    currentPlanId.value = plan.id;
    currentPlan.value = plan;
    _didChangeSubscription = true;
    _ensureValidBillingSelection();
    _ensureSelectedPlan();

    try {
      await _fetchCurrentPlan();
    } catch (_) {
      // Local plan state is already updated above.
    }

    EasyLoading.showSuccess(
      '${plan.name} is now selected.',
      duration: const Duration(seconds: 2),
    );
  }

  Future<UserPaymentHistoryResponse> _fetchPaymentHistoryReport(
    String authToken,
  ) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.showPaymentHistory,
      token: authToken,
    );

    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Unable to load payment history.',
      );
    }

    final Map<String, dynamic>? payload = _asStringMap(response.responseData);
    if (payload == null) {
      throw Exception('Unexpected payment history response.');
    }

    return UserPaymentHistoryResponse.fromJson(payload);
  }

  int? get _storedPlanId {
    final String raw = (StorageService.planId ?? '').trim();
    if (raw.isEmpty || raw == 'null') {
      return null;
    }
    return int.tryParse(raw);
  }

  String? get _authorizationToken {
    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) return null;
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) return 'Bearer $token';
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  int _resolvePlanDuration(ProfessionalSubscriptionPlan plan) {
    switch (plan.normalizedBillingCycle) {
      case 'yearly':
        return 365;
      case 'monthly':
        return 30;
      case 'half_annual':
        return plan.duration ?? 182;
      case 'days':
        return plan.duration ?? 7;
      case 'custom':
        return 365;
      default:
        return 30;
    }
  }

  String _resolveBillingForApi(String billingCycle) {
    switch (billingCycle) {
      case 'yearly':
        return 'annual';
      case 'half_annual':
        return 'monthly';
      default:
        return 'monthly';
    }
  }

  Map<String, dynamic> _buildCancelRequestBody(
    ProfessionalSubscriptionPlan plan,
  ) {
    final String professionType =
        (StorageService.professionType ?? '').trim().toLowerCase();
    final String userType =
        (StorageService.userType ?? StorageService.role ?? '')
            .trim()
            .toLowerCase();

    return <String, dynamic>{
      'plan_id': plan.id,
      'plan_type': plan.planType,
      'billing': _resolveBillingForApi(plan.normalizedBillingCycle),
      'billing_cycle': plan.normalizedBillingCycle,
      if (professionType.isNotEmpty) 'profession_type': professionType,
      if (userType.isNotEmpty) 'user_type': userType,
    };
  }

  bool _isCancellationWindowMessage(String rawMessage) {
    final String normalized = rawMessage.trim().toLowerCase();
    return normalized.contains('can only cancel after');
  }

  String _friendlyCancellationMessage({
    required ProfessionalSubscriptionPlan plan,
    required String rawMessage,
  }) {
    final String normalized = rawMessage.trim();
    if (normalized.isEmpty) {
      return 'Unable to cancel your subscription right now.';
    }

    final RegExpMatch? cancelAfterMatch = RegExp(
      r'cancel after\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(normalized);

    if (cancelAfterMatch != null) {
      final String availableDate = cancelAfterMatch.group(1)!.trim();
      final String commitmentLabel =
          plan.normalizedBillingCycle == 'half_annual'
              ? 'This plan has a 6 month minimum commitment.'
              : 'This plan cannot be cancelled yet.';
      return '$commitmentLabel You can cancel it on or after $availableDate.';
    }

    return normalized;
  }

  String? _extractResponseMessage(dynamic payload) {
    final Map<String, dynamic>? root = _asStringMap(payload);
    final String message = (root?['message'] ?? '').toString().trim();
    if (message.isEmpty || message.toLowerCase() == 'null') {
      return null;
    }
    return message;
  }

  List<dynamic> _extractPlanList(dynamic payload) {
    if (payload is List) {
      return payload;
    }

    final Map<String, dynamic>? map = _asStringMap(payload);
    if (map == null) {
      return const <dynamic>[];
    }

    final dynamic nested = map['data'] ?? map['plans'] ?? map['items'];
    if (nested is List) {
      return nested;
    }
    return const <dynamic>[];
  }

  String _extractCheckoutUrl(dynamic payload) {
    final Map<String, dynamic>? root = _asStringMap(payload);
    final Map<String, dynamic>? nested = _asStringMap(root?['data']);
    final List<dynamic> candidates = <dynamic>[
      root?['checkout_url'],
      root?['url'],
      nested?['checkout_url'],
      nested?['url'],
      nested?['payment_url'],
      root?['payment_url'],
    ];

    for (final dynamic candidate in candidates) {
      final String value = (candidate ?? '').toString().trim();
      if (value.isNotEmpty && value != 'null') {
        return value;
      }
    }
    return '';
  }

  String _buildContactSalesMessage(String planName) {
    final String trimmedName = planName.trim();
    if (trimmedName.isEmpty) {
      return 'I would like to learn more about your custom professional plans.';
    }
    return 'I am interested in the $trimmedName plan.';
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic item) => MapEntry(key.toString(), item),
      );
    }
    return null;
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString().trim();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }
}
