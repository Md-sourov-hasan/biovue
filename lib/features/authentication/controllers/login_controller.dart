import 'package:biovue/core/core.dart';
import 'package:biovue/core/services/app_flow_service.dart';
import 'package:biovue/features/authentication/data/models/login_model.dart';
import 'package:biovue/features/authentication/data/services/login_api_service.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class LoginRoleOption {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const LoginRoleOption({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });
}

class LoginController extends GetxController {
  LoginController({LoginApiService? apiService})
      : _apiService = apiService ?? LoginApiService();

  final LoginApiService _apiService;
  // final NetworkCaller _networkCaller = NetworkCaller();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool hidePassword = true.obs;
  final RxBool isSubmitting = false.obs;

  static const List<LoginRoleOption> roleOptions = [
    LoginRoleOption(
      value: 'individual',
      label: 'Individual User',
      icon: Icons.person_outline_rounded,
      iconColor: Color(0xFF1B72E8),
      iconBgColor: Color(0xFFE8F0FE),
    ),
    LoginRoleOption(
      value: 'trainer',
      label: 'Trainer / Coach',
      icon: Icons.fitness_center_rounded,
      iconColor: Color(0xFF137333),
      iconBgColor: Color(0xFFE6F4EA),
    ),
    LoginRoleOption(
      value: 'supplier',
      label: 'Supplement Supplier',
      icon: Icons.local_mall_outlined,
      iconColor: Color(0xFFB06000),
      iconBgColor: Color(0xFFFEF7E0),
    ),
  ];

  final RxString selectedLoginRole = 'individual'.obs;

  void togglePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  Future<void> submitLogin() async {
    final String email = emailController.text.trim();
    final String password = passwordController.text;

    if (!GetUtils.isEmail(email)) {
      _showError('Please enter a valid email address.');
      return;
    }

    if (password.isEmpty) {
      _showError('Please enter your password.');
      return;
    }

    isSubmitting.value = true;

    try {
      final recaptcha = await RecaptchaService.createPayload(action: 'login');

      final request = LoginRequestModel(
        email: email,
        password: password,
        recaptcha: recaptcha,
      );

      EasyLoading.show(
        status: 'Logging in...',
        maskType: EasyLoadingMaskType.black,
      );

      final result = await _apiService.login(request);

      AppLoggerHelper.debug('Response message: "${result.message}"');

      // Extract data from response
      final String token = result.data?['token'] ?? '';
      final String tokenType = result.data?['token_type'] ?? '';
      final String userId = result.data?['user']?['id']?.toString() ?? '';
      final String role = result.data?['user']?['role'] ?? '';
      final String planId = result.data?['user']?['plan_id']?.toString() ?? '';
      final String planName = result.data?['user']?['plan_name'] ?? '';
      final int planDuration = result.data?['user']?['plan_duration'] ?? 0;
      final String professionType =
          result.data?['user']?['profession_type']?.toString() ?? '';
      final String userType =
          result.data?['user']?['user_type']?.toString() ?? '';
      final String profileCompletedMessage =
          result.data?['user']?['is_profile_completed']?.toString() ?? '';

      // Validate profession/user type against selected role
      final String selectedRole = selectedLoginRole.value;
      if (selectedRole == 'individual') {
        if (userType != 'individual') {
          throw Exception('This email is not registered as an Individual User.');
        }
      } else if (selectedRole == 'trainer') {
        if (userType != 'professional' ||
            (professionType != 'trainer_coach' && professionType != 'nutritionist')) {
          throw Exception('This email is not registered as a Trainer / Coach.');
        }
      } else if (selectedRole == 'supplier') {
        if (userType != 'professional' || professionType != 'supplement_supplier') {
          throw Exception('This email is not registered as a Supplement Supplier.');
        }
      }

      // Save login data to storage
      await StorageService.saveLoginData(
        token: token,
        tokenType: tokenType,
        id: userId,
        role: role,
        planId: planId,
        planName: planName,
        planDuration: planDuration,
        professionType: professionType,
        userType: userType,
        profileCompletedMessage: profileCompletedMessage,
      );

      // Print stored data for verification
      StorageService.debugPrintStorageData();

      final Map<String, dynamic>? pendingPlan = StorageService.pendingPlan;
      final bool hasPendingFreeTrial =
          pendingPlan != null && pendingPlan['is_free'] == true;
      bool pendingFreeTrialFailed = false;
      if (hasPendingFreeTrial) {
        final bool activated = await _activatePendingFreeTrial(
          authToken: _formatAuthToken(token: token, tokenType: tokenType),
          pendingPlan: pendingPlan,
        );
        if (activated) {
          await StorageService.clearPendingPlan();
        } else {
          pendingFreeTrialFailed = true;
        }
      } else {
        await StorageService.clearPendingPlan();
      }

      final String? createProfileRoute =
          AppFlowService.resolveCreateProfileRouteIfNeeded(
        userType: userType,
        professionType: professionType,
        profileCompletedMessage: profileCompletedMessage,
      );

      if (createProfileRoute != null) {
        Get.offAllNamed(createProfileRoute);
        if (pendingFreeTrialFailed) {
          EasyLoading.showError(
              'Could not start your free trial. Please try again from Plans.');
        }
        return;
      }

      final String navigationRoute = AppFlowService.resolveDashboardRoute(
        professionType: professionType,
      );

      // Old post-login continuation logic is intentionally disabled.
      // final bool pendingHandled = await _handlePendingPlanAfterLogin(
      //   authToken: _formatAuthToken(token: token, tokenType: tokenType),
      //   professionType: professionType,
      // );
      // if (pendingHandled) {
      //   return;
      // }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.offAllNamed(navigationRoute);
          if (pendingFreeTrialFailed) {
            EasyLoading.showError(
                'Could not start your free trial. Please try again from Plans.');
          }
        } catch (navError) {
          _showError('Navigation error: $navError');
        }
      });
    } catch (e) {
      debugPrint('Error type: ${e.runtimeType}');
      _showError(_normalizeErrorMessage(e));
    } finally {
      EasyLoading.dismiss();
      isSubmitting.value = false;
    }
  }

  String _formatAuthToken({required String token, required String tokenType}) {
    final String trimmedToken = token.trim();
    if (trimmedToken.isEmpty) return '';
    final String type = tokenType.trim();
    if (type.isEmpty) return 'Bearer $trimmedToken';
    return '${type[0].toUpperCase()}${type.substring(1)} $trimmedToken';
  }

  Future<bool> _activatePendingFreeTrial({
    required String authToken,
    required Map<String, dynamic>? pendingPlan,
  }) async {
    final int? planId = pendingPlan?['plan_id'] as int?;
    if (planId == null || authToken.trim().isEmpty) return false;

    try {
      final String billingCycle =
          (pendingPlan?['billing_cycle'] ?? '').toString().trim().toLowerCase();
      final String billing = billingCycle == 'yearly' ||
              billingCycle == 'annual' ||
              billingCycle == 'annually'
          ? 'annual'
          : 'monthly';
      final response = await NetworkCaller().postRequest(
        ApiEndpoints.subscribe,
        body: {'plan_id': planId, 'billing': billing},
        token: authToken,
        timeoutSeconds: 90,
      );
      if (!response.isSuccess) return false;

      final int duration = (pendingPlan?['duration'] as int?) ??
          (billingCycle == 'days' ? 7 : (billing == 'annual' ? 365 : 30));
      await StorageService.savePlanData(
        planId: planId.toString(),
        planName: 'Free Trial',
        planDuration: duration,
        activatedAt: DateTime.now(),
      );
      try {
        await UserPlanAccessController.ensureRegistered().refresh(force: true);
      } catch (error) {
        debugPrint('Free trial activated; plan refresh failed: $error');
      }
      return true;
    } catch (error) {
      debugPrint('Could not activate pending free trial: $error');
      return false;
    }
  }

  void _showError(String message) {
    final String safeMessage = _truncateMessage(message);
    EasyLoading.showError(
      safeMessage,
      duration: const Duration(seconds: 3),
      dismissOnTap: true,
    );
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  String _truncateMessage(String message, {int maxLength = 240}) {
    final String trimmed = message.trim();
    if (trimmed.length <= maxLength) {
      return trimmed;
    }
    return '${trimmed.substring(0, maxLength)}...';
  }

  /*
  // Previous post-login checkout continuation logic has been disabled.
  // The active rule is now:
  // login success -> profile completion check -> create profile/dashboard.

  String _formatAuthToken({
    required String token,
    required String tokenType,
  }) {
    final String trimmedToken = token.trim();
    if (trimmedToken.isEmpty) return '';
    final String type = tokenType.trim();
    if (type.isEmpty) return 'Bearer $trimmedToken';
    return '${type[0].toUpperCase()}${type.substring(1)} $trimmedToken';
  }

  Future<bool> _handlePendingPlanAfterLogin({
    required String authToken,
    required String professionType,
  }) async {
    return false;
  }

  Future<bool> _claimFreeTrial({
    required String authToken,
    required int planId,
    required String billingCycle,
  }) async {
    return false;
  }

  Future<String?> _startCheckout({
    required String authToken,
    required int planId,
    required String billingCycle,
  }) async {
    return null;
  }

  String _resolveBillingForApi(String billingCycle) {
    return 'monthly';
  }
  */

  @override
  void onClose() {
    emailController.clear();
    passwordController.clear();
    // emailController.dispose();
    // passwordController.dispose();
    super.onClose();
  }
}
