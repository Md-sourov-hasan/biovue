import 'dart:convert';

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/widgets/contact_sales_dialog.dart';
import 'package:biovue/core/core.dart';
import 'package:biovue/core/services/app_flow_service.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/utils/device/device_utility.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/checkouut/controller/checkout_webview_controller.dart';
import 'package:biovue/features/Landingpage/home/presentation/widgets/landingpage_widgets/subscription_card.dart';
import 'package:biovue/features/checkouut/screen/checkout_webview.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class SubscriptionPlan {
  final int? planId;
  final String title;
  final String? subtitle;
  final String price;
  final String period;
  final String planType;
  final String billingCycle;
  final int? duration;
  final bool isCustom;
  final bool isFree;
  final String? trialNote;
  final String description;
  final List<SubscriptionFeature> features;
  final String buttonText;
  final String? footnote;

  const SubscriptionPlan({
    required this.planId,
    required this.title,
    this.subtitle,
    required this.price,
    required this.period,
    required this.planType,
    required this.billingCycle,
    this.duration,
    required this.isCustom,
    required this.isFree,
    this.trialNote,
    required this.description,
    required this.features,
    required this.buttonText,
    this.footnote,
  });
}

class SubscriptionController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();
  final RxBool isProfessionalSelected = false.obs;
  final RxBool isLoadingPlans = false.obs;
  final RxnInt processingPlanId = RxnInt();
  final RxString plansError = ''.obs;
  final RxList<SubscriptionPlan> individualPlans = <SubscriptionPlan>[].obs;
  final RxList<SubscriptionPlan> professionalPlans = <SubscriptionPlan>[].obs;
  final RxString selectedBillingCycle = 'monthly'.obs;
  String? _lastRoutePlanType;
  String? _lastRouteBilling;

  @override
  void onInit() {
    super.onInit();
    fetchPricePlans();
  }

  void applyRouteSelection(dynamic args) {
    String? planType;
    String? billingCycle;
    if (args is String) {
      planType = args;
    } else if (args is Map) {
      final dynamic rawPlanType = args['plan_type'] ?? args['audience'];
      final dynamic rawBilling = args['billing_cycle'] ?? args['billing'];
      planType = rawPlanType?.toString();
      billingCycle = rawBilling?.toString();
    }

    final String? normalizedPlan = planType?.toString().trim().toLowerCase();
    final String? normalizedBilling =
        billingCycle?.toString().trim().toLowerCase();
    if (_lastRoutePlanType == normalizedPlan &&
        _lastRouteBilling == normalizedBilling) {
      return;
    }
    _lastRoutePlanType = normalizedPlan;
    _lastRouteBilling = normalizedBilling;

    _setAudience(planType);
    _setBillingCycle(billingCycle);
  }

  void _setAudience(String? planType) {
    final String normalized = (planType ?? '').toString().trim().toLowerCase();
    if (normalized == 'professional') {
      isProfessionalSelected.value = true;
      return;
    }
    if (normalized == 'individual') {
      isProfessionalSelected.value = false;
    }
  }

  void _setBillingCycle(String? billingCycle) {
    final String? normalized = _normalizeBillingCycle(billingCycle);
    if (normalized != null) {
      selectedBillingCycle.value = normalized;
    }
  }

  void toggleBillingCycle() {
    selectedBillingCycle.value =
        selectedBillingCycle.value == 'monthly' ? 'yearly' : 'monthly';
  }

  String get audienceLabel =>
      isProfessionalSelected.value ? "For Professional" : "For Individual";

  String get toggleLeftLabel => "Monthly";
  String get toggleRightLabel => "Annually";
  bool get isAnnualSelected => selectedBillingCycle.value == 'yearly';
  bool get showBillingToggle => !isProfessionalSelected.value;

  String get headerTitle => "Choose your health journey.";

  String get headerSubtitle => isProfessionalSelected.value
      ? "For Business Professionals we will require a minimum 6 months commitment."
      : "Start with a free AI trial, then unlock deeper insights, progress tracking, and personalized projections";

  List<SubscriptionPlan> get currentPlans {
    if (isProfessionalSelected.value) {
      return professionalPlans.toList();
    }

    final String targetBilling = selectedBillingCycle.value;
    return individualPlans
        .where(
          (plan) =>
              plan.planType == 'individual' &&
              (plan.billingCycle == targetBilling ||
                  (targetBilling == 'monthly' &&
                      (plan.billingCycle == 'custom' ||
                          plan.billingCycle == 'days'))),
        )
        .toList();
  }

  String get emptyPlansMessage {
    if (isProfessionalSelected.value) {
      return "No professional plans available.";
    }
    final String cycleLabel =
        selectedBillingCycle.value == 'yearly' ? 'Annually' : 'Monthly';
    return "No plans for $cycleLabel.";
  }

  Future<void> fetchPricePlans() async {
    try {
      isLoadingPlans.value = true;
      plansError.value = '';

      final response = await _networkCaller.getRequest(ApiEndpoints.pricePlans);
      if (!response.isSuccess) {
        plansError.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load plans';
        return;
      }

      final dynamic payload = response.responseData;
      final List<dynamic> rawPlans = _extractPlanList(payload);
      final List<SubscriptionPlan> individual = <SubscriptionPlan>[];
      final List<SubscriptionPlan> professional = <SubscriptionPlan>[];

      for (final raw in rawPlans) {
        final Map<String, dynamic>? planJson = _asStringMap(raw);
        if (planJson == null) continue;
        final bool isActive = _isPlanActive(planJson['status']);
        if (!isActive) continue;

        final plan = _mapPlan(planJson);
        final String planType =
            (planJson['plan_type'] ?? '').toString().trim().toLowerCase();
        if (planType == 'professional') {
          professional.add(plan);
        } else {
          individual.add(plan);
        }
      }

      individual.sort((a, b) {
        final bool aIsFreeTrial = a.title.toLowerCase() == 'free trial';
        final bool bIsFreeTrial = b.title.toLowerCase() == 'free trial';
        if (aIsFreeTrial && !bIsFreeTrial) return -1;
        if (!aIsFreeTrial && bIsFreeTrial) return 1;
        return 0;
      });

      individualPlans.assignAll(individual);
      professionalPlans.assignAll(professional);
    } catch (e) {
      plansError.value = 'Failed to load plans: $e';
    } finally {
      isLoadingPlans.value = false;
    }
  }

  List<dynamic> _extractPlanList(dynamic payload) {
    if (payload is List) {
      return payload;
    }
    final map = _asStringMap(payload);
    if (map != null) {
      final dynamic data = map['data'] ?? map['plans'] ?? map['items'];
      if (data is List) {
        return data;
      }
    }
    return <dynamic>[];
  }

  SubscriptionPlan _mapPlan(Map<String, dynamic> json) {
    final String name = (json['name'] ?? '').toString();
    final int? planId = _toInt(json['id'] ?? json['plan_id']);
    final String rawBillingCycle =
        (json['billing_cycle'] ?? '').toString().toLowerCase();
    final String billingCycle =
        _normalizeBillingCycle(rawBillingCycle) ?? rawBillingCycle;
    final int? duration = _toInt(json['duration']);
    final int? memberLimit = _toInt(json['member_limit']);
    final String priceRaw = (json['price'] ?? '0').toString();
    final bool isEnterprise = name.trim().toLowerCase() == 'enterprise';
    final bool isCustom = billingCycle == 'custom' || isEnterprise;
    final bool isFree = _isFreeTrialPlan(
      name: name,
      billingCycle: billingCycle,
      duration: duration,
      price: priceRaw,
    );
    final String planType = (json['plan_type'] ?? '').toString().toLowerCase();

    final String price = isCustom ? 'Custom' : '\$${_normalizePrice(priceRaw)}';
    final String period = _resolvePeriod(
      billingCycle: billingCycle,
      duration: duration,
      isCustom: isCustom,
    );

    final List<SubscriptionFeature> features = (json['features'] is List)
        ? (json['features'] as List)
            .map((f) => SubscriptionFeature(text: f.toString()))
            .toList()
        : <SubscriptionFeature>[];

    final String buttonText = _resolveButtonText(
      planType: planType,
      isCustom: isCustom,
      isFree: isFree,
      name: name,
    );

    return SubscriptionPlan(
      planId: planId,
      title: name,
      subtitle: memberLimit != null
          ? 'Up to $memberLimit clients'
          : (isEnterprise ? 'Unlimited clients' : null),
      price: price,
      period: period,
      planType: planType,
      billingCycle: billingCycle,
      isCustom: isCustom,
      isFree: isFree,
      trialNote:
          isFree && duration != null ? '$duration days free trial' : null,
      description: '',
      features: features,
      buttonText: buttonText,
      footnote: isFree && duration != null ? 'Free for $duration days' : null,
    );
  }

  String _resolvePeriod({
    required String billingCycle,
    required int? duration,
    required bool isCustom,
  }) {
    if (isCustom) return '';
    if (billingCycle == 'monthly') return '/Month';
    if (billingCycle == 'yearly') return '/Year';
    if (billingCycle == 'days' && duration != null) return 'for $duration days';
    return billingCycle.isNotEmpty ? '/$billingCycle' : '';
  }

  String? _normalizeBillingCycle(String? billingCycle) {
    if (billingCycle == null) return null;
    final String normalized = billingCycle.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    if (normalized == 'monthly' || normalized == 'month') return 'monthly';
    if (normalized == 'yearly' ||
        normalized == 'annual' ||
        normalized == 'annually' ||
        normalized == 'year') {
      return 'yearly';
    }
    return normalized;
  }

  String _resolveButtonText({
    required String planType,
    required bool isCustom,
    required bool isFree,
    required String name,
  }) {
    if (isCustom) return 'Contact to Sales';
    if (name.trim().toLowerCase() == 'enterprise') return 'Contact Sales';
    if (isFree) return 'Start Free Trial';
    if (planType == 'professional') return 'Buy Plan $name';
    return 'Upgrade To $name';
  }

  String _normalizePrice(String raw) {
    final value = double.tryParse(raw);
    if (value == null) return raw;
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  bool _isPlanActive(dynamic statusValue) {
    if (statusValue == null) return true;
    if (statusValue is bool) return statusValue;
    if (statusValue is num) return statusValue == 1;
    final String normalized = statusValue.toString().trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'active';
  }

  bool _isFreeTrialPlan({
    required String name,
    required String billingCycle,
    required int? duration,
    required String price,
  }) {
    final String normalizedName = name.trim().toLowerCase();
    final double? numericPrice = double.tryParse(price.trim());
    return normalizedName.contains('trial') ||
        billingCycle == 'days' ||
        (duration != null && duration <= 7 && numericPrice == 0);
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map(
        (k, v) => MapEntry(k.toString(), v),
      );
    }
    return null;
  }

  Future<void> subscribeToPlan(SubscriptionPlan plan) async {
    if (processingPlanId.value != null) return;
    final String? createProfileRoute =
        AppFlowService.resolveCreateProfileRouteIfNeeded();
    if (createProfileRoute != null) {
      EasyLoading.showInfo(
        'Complete your profile before starting a subscription.',
        duration: const Duration(seconds: 3),
        dismissOnTap: true,
      );
      Get.offAllNamed(createProfileRoute);
      return;
    }
    if (!_isPlanAllowedForUser(plan)) {
      return;
    }
    if (plan.isCustom) {
      await _showContactSalesDialog(planName: plan.title);
      return;
    }
    final String existingPlanId = (StorageService.planId ?? '').trim();
    if ((int.tryParse(existingPlanId) ?? 0) > 0) {
      EasyLoading.showInfo(
        'You already have a plan.',
        duration: const Duration(seconds: 2),
        dismissOnTap: true,
      );
      _navigateToOverview();
      return;
    }
    final String? authToken = _authorizationToken;
    if (authToken == null) {
      await StorageService.savePendingPlan(
        planId: plan.planId,
        billingCycle: plan.billingCycle,
        isFree: plan.isFree,
        isCustom: plan.isCustom,
        planType: plan.planType,
        duration: plan.duration,
      );
      await _showAuthRequiredDialog();
      return;
    }
    if (plan.planId == null) {
      EasyLoading.showError('Plan ID missing. Please try again.');
      return;
    }
    if (plan.isFree) {
      await _startFreeTrial(plan: plan, authToken: authToken);
      return;
    }
    await _startPaidCheckout(plan: plan, authToken: authToken);
  }

  Future<void> _startFreeTrial({
    required SubscriptionPlan plan,
    required String authToken,
  }) async {
    if (plan.planId == null) {
      EasyLoading.showError('Plan ID missing. Please try again.');
      return;
    }
    processingPlanId.value = plan.planId;
    try {
      final String billing = _resolveBillingForApi(plan.billingCycle);
      final response = await _networkCaller.postRequest(
        ApiEndpoints.subscribe,
        body: {
          'plan_id': plan.planId,
          'billing': billing,
        },
        token: authToken,
        timeoutSeconds: 90,
      );
      if (!response.isSuccess) {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to start free trial',
        );
        return;
      }
      await StorageService.clearPendingPlan();
      await StorageService.savePlanData(
        planId: plan.planId!.toString(),
        planName: plan.title,
        planDuration: _resolvePlanDuration(plan),
        activatedAt: DateTime.now(),
      );
      await UserPlanAccessController.ensureRegistered().refresh(force: true);
      _navigateToOverview();
    } catch (e) {
      EasyLoading.showError('Failed to start free trial: $e');
    } finally {
      processingPlanId.value = null;
    }
  }

  Future<void> _startPaidCheckout({
    required SubscriptionPlan plan,
    required String authToken,
  }) async {
    if (plan.planId == null) {
      EasyLoading.showError('Plan ID missing. Please try again.');
      return;
    }
    processingPlanId.value = plan.planId;
    try {
      final String billing = _resolveBillingForApi(plan.billingCycle);
      final response = await _networkCaller.postRequest(
        ApiEndpoints.subscribe,
        body: {
          'plan_id': plan.planId,
          'billing': billing,
        },
        token: authToken,
        timeoutSeconds: 90,
      );
      AppLoggerHelper.debug(
          "payemnt process ; ${jsonEncode(response.responseData)}");

      if (!response.isSuccess) {
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to start subscription',
        );
        return;
      }

      final payload = _asStringMap(response.responseData);
      final String checkoutUrl =
          (payload?['checkout_url'] ?? payload?['url'] ?? '').toString();
      if (checkoutUrl.isEmpty) {
        EasyLoading.showError('Checkout URL missing. Please try again.');
        return;
      }
      final bool isPhysical = await AppDeviceUtility.isPhysicalDevice();
      if (!isPhysical) {
        AppDeviceUtility.launchUrl(checkoutUrl);
        return;
      }
      final result = await Get.to(() => CheckoutWebView(url: checkoutUrl));
      if (result == CheckoutResult.success) {
        await StorageService.clearPendingPlan();
        await StorageService.savePlanData(
          planId: plan.planId!.toString(),
          planName: plan.title,
          planDuration: _resolvePlanDuration(plan),
          activatedAt: DateTime.now(),
        );
        _navigateToOverview();
      }
    } catch (e) {
      EasyLoading.showError('Failed to start subscription: $e');
    } finally {
      processingPlanId.value = null;
    }
  }

  bool _isPlanAllowedForUser(SubscriptionPlan plan) {
    final String? token = StorageService.token;
    if (token == null || token.trim().isEmpty) {
      return true;
    }
    final String? userPlanType = _resolveUserPlanTypeFromStorage();
    if (userPlanType == null || userPlanType.isEmpty) {
      return true;
    }
    if (plan.planType == userPlanType) {
      return true;
    }
    final String planLabel =
        plan.planType == 'professional' ? 'professional' : 'individual';
    final String userLabel =
        userPlanType == 'professional' ? 'professional' : 'individual';
    EasyLoading.showError(
      'This plan is for $planLabel accounts. Your account is $userLabel.',
      duration: const Duration(seconds: 3),
      dismissOnTap: true,
    );
    return false;
  }

  String? _resolveUserPlanTypeFromStorage() {
    final String role = (StorageService.role ?? '').trim().toLowerCase();
    final String profession =
        (StorageService.professionType ?? '').trim().toLowerCase();
    if (role == 'professional') {
      return 'professional';
    }
    if (profession == 'trainer_coach' ||
        profession == 'nutritionist' ||
        profession == 'supplement_supplier') {
      return 'professional';
    }
    if (role.isNotEmpty || profession.isNotEmpty) {
      return 'individual';
    }
    return null;
  }

  String _resolveBillingForApi(String billingCycle) {
    final String normalized = billingCycle.trim().toLowerCase();
    if (normalized == 'yearly' ||
        normalized == 'annual' ||
        normalized == 'annually') {
      return 'annual';
    }
    if (normalized == 'monthly' || normalized == 'month') {
      return 'monthly';
    }
    return 'monthly';
  }

  int _resolvePlanDuration(SubscriptionPlan plan) {
    if (plan.duration != null && plan.duration! > 0) return plan.duration!;
    final String normalized = plan.billingCycle.trim().toLowerCase();
    if (normalized == 'yearly' ||
        normalized == 'annual' ||
        normalized == 'annually') {
      return 365;
    }
    if (normalized == 'monthly' || normalized == 'month') {
      return 30;
    }
    if (normalized == 'days') {
      return 7;
    }
    return 0;
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) return null;
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) return 'Bearer $token';
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  void _navigateToOverview() {
    final String route = AppFlowService.resolveDashboardRoute();
    Get.offAllNamed(route);
  }

  Future<void> _showContactSalesDialog({required String planName}) async {
    final bool submitted = await showContactSalesDialog(
          initialMessage: _buildContactSalesMessage(planName),
        ) ??
        false;
    if (submitted) {
      _navigateToOverview();
    }
  }

  String _buildContactSalesMessage(String planName) {
    final String trimmedName = planName.trim();
    if (trimmedName.isEmpty) {
      return 'I would like to learn more about your custom plans.';
    }
    return 'I am interested in the $trimmedName plan.';
  }

  Future<void> _showAuthRequiredDialog() async {
    await Get.dialog<void>(
      Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Login required',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sign in to continue to checkout. If you are new, create your account first.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.subscriptionBodyText,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                        Get.offAllNamed(AppRoute.getRoleselection());
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor:
                            AppColors.primarybutton.withValues(alpha: 0.08),
                        foregroundColor: AppColors.primarybutton,
                        side: BorderSide(
                          color:
                              AppColors.primarybutton.withValues(alpha: 0.28),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Register'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.offAllNamed(AppRoute.getLoginscreen());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primarybutton,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Login'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
