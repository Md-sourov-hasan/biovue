import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/widgets/contact_sales_dialog.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/plan_service.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/settings/models/user_payment_history_models.dart';
import 'package:biovue/features/User/presentation/settings/presentation/payment_history_screen.dart';
import 'package:biovue/features/checkouut/controller/checkout_webview_controller.dart';
import 'package:biovue/features/checkouut/screen/checkout_webview.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class TrainerSubscriptionPlan {
  const TrainerSubscriptionPlan({
    required this.id,
    required this.name,
    required this.planType,
    required this.billingCycle,
    required this.price,
    required this.status,
    this.memberLimit,
    this.duration,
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
    return normalized;
  }

  String get displayBillingCycle {
    switch (normalizedBillingCycle) {
      case 'yearly':
        return 'Annual Billing';
      case 'monthly':
        return 'Monthly Billing';
      case 'days':
        return duration != null ? '$duration Day Access' : 'Trial Access';
      case 'custom':
        return 'Custom Billing';
      default:
        return normalizedBillingCycle.isEmpty
            ? 'Professional Plan'
            : '${_capitalize(normalizedBillingCycle)} Billing';
    }
  }

  String get displayPrice {
    if (isCustom) return 'Custom';
    return '\$${_normalizePrice(price)}';
  }

  String get displayPeriod {
    if (isCustom) return '';
    switch (normalizedBillingCycle) {
      case 'yearly':
        return '/yr';
      case 'monthly':
        return '/mo';
      case 'days':
        return duration != null ? 'for $duration days' : '';
      default:
        return normalizedBillingCycle.isEmpty ? '' : '/$normalizedBillingCycle';
    }
  }

  String get subtitle {
    if (memberLimit != null && memberLimit! > 0) {
      return 'Up to $memberLimit client accounts';
    }
    if (isCustom) {
      return 'Unlimited client accounts';
    }
    return 'Professional coaching access';
  }

  String get trailingNote {
    if (features.length > 1) {
      return features[1];
    }
    if (features.isNotEmpty) {
      return features.first;
    }
    return subtitle;
  }

  List<String> get previewBenefits {
    if (features.isEmpty) {
      return const <String>[];
    }
    return features.take(2).toList();
  }

  IconData get icon {
    final String normalizedName = name.trim().toLowerCase();
    if (normalizedName.contains('enterprise')) {
      return Icons.apartment_rounded;
    }
    if (normalizedName.contains('tier 3')) {
      return Icons.workspace_premium_rounded;
    }
    if (normalizedName.contains('tier 2')) {
      return Icons.auto_awesome_rounded;
    }
    return Icons.groups_2_outlined;
  }

  factory TrainerSubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return TrainerSubscriptionPlan(
      id: _toInt(json['id'] ?? json['plan_id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      planType: (json['plan_type'] ?? '').toString().trim().toLowerCase(),
      billingCycle:
          (json['billing_cycle'] ?? '').toString().trim().toLowerCase(),
      price: (json['price'] ?? '0').toString(),
      status: _toBool(json['status']),
      memberLimit: _toInt(json['member_limit']),
      duration: _toInt(json['duration']),
      features: _toStringList(json['features']),
    );
  }

  factory TrainerSubscriptionPlan.fromPlanDetails(PlanDetails details) {
    return TrainerSubscriptionPlan(
      id: details.id,
      name: details.name,
      planType: details.planType,
      billingCycle: details.billingCycle,
      price: details.price,
      status: details.status,
      memberLimit: details.memberLimit,
      duration: details.duration,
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

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}

class TrainerSubscriptionBillingController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();
  final PlanService _planService = PlanService();

  final RxBool isInitialLoading = true.obs;
  final RxString loadError = ''.obs;
  final RxList<TrainerSubscriptionPlan> professionalPlans =
      <TrainerSubscriptionPlan>[].obs;
  final RxString selectedBillingCycle = 'monthly'.obs;
  final RxnInt selectedPlanId = RxnInt();
  final RxnInt currentPlanId = RxnInt();
  final Rxn<TrainerSubscriptionPlan> currentPlan =
      Rxn<TrainerSubscriptionPlan>();
  final RxnInt processingPlanId = RxnInt();
  final RxBool isCancellingPlan = false.obs;
  final RxBool isLoadingPaymentHistory = false.obs;

  bool _didChangeSubscription = false;

  String get backLabel => 'Back to Settings';
  String get pageTitle => 'Manage Subscription';
  String get pageSubtitle => 'Control your plan, billing, and client access';
  String get sectionTitle => 'Billing Cycle';
  String get secondaryButtonLabel => 'Back To Settings';

  List<String> get billingCycles => const <String>['monthly', 'yearly'];

  bool get showBillingChooser => true;

  String get selectedBillingCycleLabel =>
      displayBillingChipLabel(selectedBillingCycle.value);

  String get billingHint {
    return 'Switch between monthly and annual plans. If a category has no plans yet, we will show that here.';
  }

  List<TrainerSubscriptionPlan> get visiblePlans {
    final String currentBilling = selectedBillingCycle.value;
    return professionalPlans.where((TrainerSubscriptionPlan plan) {
      if (currentBilling == 'monthly') {
        return plan.normalizedBillingCycle == 'monthly' || plan.isCustom;
      }
      return plan.normalizedBillingCycle == currentBilling;
    }).toList();
  }

  String get emptyPlansTitle =>
      'No ${selectedBillingCycleLabel.toLowerCase()} plans set yet.';

  String get emptyPlansSubtitle =>
      'There are no professional ${selectedBillingCycleLabel.toLowerCase()} plans available right now.';

  TrainerSubscriptionPlan? get selectedPlan {
    final int? id = selectedPlanId.value;
    if (id == null) return null;
    for (final TrainerSubscriptionPlan plan in professionalPlans) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  String get currentPlanLabel =>
      currentPlan.value == null ? 'Plan Status' : 'Current Plan';

  String get currentBillingLabel =>
      currentPlan.value?.displayBillingCycle ?? 'No Active Subscription';

  String get currentPlanName =>
      currentPlan.value?.name ?? 'Choose a Professional Plan';

  String get statusLabel =>
      currentPlan.value == null ? '• No Active Plan' : '• Active';

  String get summaryFootnote {
    final TrainerSubscriptionPlan? plan = currentPlan.value;
    if (plan == null) {
      return 'Pick a professional tier to unlock trainer billing and client access.';
    }
    return plan.trailingNote;
  }

  String get summarySideLabel {
    final TrainerSubscriptionPlan? plan = currentPlan.value;
    if (plan == null) {
      return 'SELECT A PLAN';
    }
    if (plan.isCustom) {
      return 'CUSTOM ARRANGEMENT';
    }
    if (plan.memberLimit != null && plan.memberLimit! > 0) {
      return 'UP TO ${plan.memberLimit} CLIENTS';
    }
    return 'ACTIVE SUBSCRIPTION';
  }

  bool get canCancelSubscription => currentPlan.value != null;

  String get confirmButtonLabel {
    final TrainerSubscriptionPlan? plan = selectedPlan;
    if (processingPlanId.value != null) {
      return 'Processing...';
    }
    if (plan == null) {
      return 'Choose a Plan';
    }
    if (plan.id == currentPlanId.value) {
      return 'Current Plan Selected';
    }
    if (plan.isCustom) {
      return 'Contact Sales';
    }
    if (plan.isFree) {
      return 'Start Free Trial';
    }
    if (currentPlanId.value != null) {
      return 'Update Subscription';
    }
    return 'Continue to Checkout';
  }

  bool get isProcessingSelection => processingPlanId.value != null;

  bool isPlanHighlighted(int planId) {
    final int? selectedId = selectedPlanId.value;
    if (selectedId != null) {
      return selectedId == planId;
    }

    return currentPlanId.value == planId &&
        visiblePlans.any((TrainerSubscriptionPlan plan) => plan.id == planId);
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

    final TrainerSubscriptionPlan? plan = selectedPlan;
    if (plan == null) {
      _ensureSelectedPlan();
      return;
    }
    if (!plan.isCustom && plan.normalizedBillingCycle != normalized) {
      _ensureSelectedPlan();
    }
  }

  void selectPlan(int planId) {
    selectedPlanId.value = planId;
  }

  Future<void> confirmChanges() async {
    if (isProcessingSelection) return;

    final TrainerSubscriptionPlan? plan = selectedPlan;
    if (plan == null) {
      EasyLoading.showInfo(
        'Please select a professional plan first.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    if (plan.id == currentPlanId.value) {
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
          'billing': _resolveBillingForApi(plan.normalizedBillingCycle),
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

      final dynamic result = await Get.to(
        () => CheckoutWebView(url: checkoutUrl),
      );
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
          'Subscription failed: ${_normalizeErrorMessage(e)}');
    } finally {
      processingPlanId.value = null;
    }
  }

  void backToSettings() {
    if (Get.previousRoute == AppRoute.getsettings()) {
      Get.back(result: _didChangeSubscription);
      return;
    }
    Get.offAllNamed(AppRoute.getsettings());
  }

  Future<void> cancelSubscription() async {
    if (isCancellingPlan.value) return;
    if (currentPlan.value == null) {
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
      final response = await _networkCaller.postRequest(
        ApiEndpoints.paymentCancel,
        token: authToken,
        sendBodyWhenNull: false,
      );

      if (!response.isSuccess) {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Unable to cancel your subscription right now.',
        );
        return;
      }

      final Map<String, dynamic>? root = _asStringMap(response.responseData);
      final String message =
          (root?['message'] ?? 'Subscription cancelled successfully.')
              .toString()
              .trim();

      await StorageService.clearPlanData();
      _planService.clearCachedPlan();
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
    final List<TrainerSubscriptionPlan> plans = <TrainerSubscriptionPlan>[];
    for (final dynamic raw in rawPlans) {
      final Map<String, dynamic>? json = _asStringMap(raw);
      if (json == null) continue;

      final TrainerSubscriptionPlan plan =
          TrainerSubscriptionPlan.fromJson(json);
      if (!plan.status || plan.planType != 'professional' || plan.id == 0) {
        continue;
      }
      plans.add(plan);
    }

    plans.sort((TrainerSubscriptionPlan a, TrainerSubscriptionPlan b) {
      if (a.isCustom && !b.isCustom) return 1;
      if (!a.isCustom && b.isCustom) return -1;
      final double aPrice = double.tryParse(a.price) ?? 0;
      final double bPrice = double.tryParse(b.price) ?? 0;
      return aPrice.compareTo(bPrice);
    });

    professionalPlans.assignAll(plans);
  }

  String _buildContactSalesMessage(String planName) {
    final String trimmedName = planName.trim();
    if (trimmedName.isEmpty) {
      return 'I would like to learn more about your professional custom plans.';
    }
    return 'I am interested in the $trimmedName plan.';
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

      final TrainerSubscriptionPlan plan =
          TrainerSubscriptionPlan.fromPlanDetails(details);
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
    for (final TrainerSubscriptionPlan plan in professionalPlans) {
      if (plan.id == storedPlanId) {
        currentPlan.value = plan;
        return;
      }
    }
  }

  void _ensureValidBillingSelection() {
    final List<String> available = billingCycles;
    if (!available.contains(selectedBillingCycle.value)) {
      selectedBillingCycle.value = available.first;
    }

    final TrainerSubscriptionPlan? plan = currentPlan.value;
    if (plan != null &&
        !plan.isCustom &&
        available.contains(plan.normalizedBillingCycle)) {
      selectedBillingCycle.value = plan.normalizedBillingCycle;
    }
  }

  void _ensureSelectedPlan() {
    final int? selectedId = selectedPlanId.value;
    if (selectedId != null &&
        visiblePlans
            .any((TrainerSubscriptionPlan plan) => plan.id == selectedId)) {
      return;
    }

    final int? activeId = currentPlanId.value;
    if (activeId != null) {
      for (final TrainerSubscriptionPlan plan in visiblePlans) {
        if (plan.id == activeId) {
          selectedPlanId.value = activeId;
          return;
        }
      }
    }

    selectedPlanId.value = null;
  }

  Future<void> _applyActivatedPlan(TrainerSubscriptionPlan plan) async {
    await StorageService.clearPendingPlan();
    await StorageService.savePlanData(
      planId: plan.id.toString(),
      planName: plan.name,
      planDuration: _resolvePlanDuration(plan),
    );
    _planService.clearCachedPlan();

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

  String get billingCycleHeadline => sectionTitle;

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

  int _resolvePlanDuration(TrainerSubscriptionPlan plan) {
    switch (plan.normalizedBillingCycle) {
      case 'yearly':
        return 365;
      case 'monthly':
        return 30;
      case 'days':
        return plan.duration ?? 7;
      default:
        return 0;
    }
  }

  String _resolveBillingForApi(String billingCycle) {
    if (billingCycle == 'yearly') {
      return 'annual';
    }
    return 'monthly';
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
