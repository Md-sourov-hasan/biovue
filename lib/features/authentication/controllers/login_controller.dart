import 'package:biovue/core/core.dart';
import 'package:biovue/core/services/app_flow_service.dart';
import 'package:biovue/features/authentication/data/models/login_model.dart';
import 'package:biovue/features/authentication/data/services/login_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  LoginController({LoginApiService? apiService})
      : _apiService = apiService ?? LoginApiService();

  final LoginApiService _apiService;
  // final NetworkCaller _networkCaller = NetworkCaller();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool hidePassword = true.obs;
  final RxBool isSubmitting = false.obs;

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

      // From now on, login should not continue into checkout or any extra
      // post-login alert flow. If a pending plan exists, we clear it here so
      // the user always follows the simpler login -> profile -> dashboard path.
      await StorageService.clearPendingPlan();

      final String? createProfileRoute =
          AppFlowService.resolveCreateProfileRouteIfNeeded(
        userType: userType,
        professionType: professionType,
        profileCompletedMessage: profileCompletedMessage,
      );

      if (createProfileRoute != null) {
        Get.offAllNamed(createProfileRoute);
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
