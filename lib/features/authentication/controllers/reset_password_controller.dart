import 'package:biovue/features/authentication/data/models/reset_password_model.dart';
import 'package:biovue/features/authentication/data/services/reset_password_api_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ResetPasswordController extends GetxController {
  ResetPasswordController({ResetPasswordApiService? apiService})
      : _apiService = apiService ?? ResetPasswordApiService();

  final ResetPasswordApiService _apiService;

  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool hideNewPassword = true.obs;
  final RxBool hideConfirmPassword = true.obs;
  final RxBool isSubmitting = false.obs;

  late final String _email;
  late final String _otp;

  @override
  void onInit() {
    super.onInit();
    final dynamic args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _email = (args['email'] ?? '').toString().toLowerCase().trim();
      _otp = (args['otp'] ?? '').toString().trim();
      debugPrint('Reset Password Screen Initialized');
      debugPrint('Email: $_email');
      debugPrint(
          'OTP: ${_otp.substring(0, _otp.length > 3 ? 3 : _otp.length)}...');
    }
  }

  void toggleNewPasswordVisibility() {
    hideNewPassword.value = !hideNewPassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    hideConfirmPassword.value = !hideConfirmPassword.value;
  }

  Future<void> submitResetPassword() async {
    debugPrint('\n\n');
    debugPrint('╔════════════════════════════════════════════════════╗');
    debugPrint('║  SUBMIT_RESET_PASSWORD_CALLED_START_12345          ║');
    debugPrint('╚════════════════════════════════════════════════════╝');
    debugPrint('isSubmitting.value: ${isSubmitting.value}');

    if (isSubmitting.value) {
      debugPrint('Already submitting, returning early');
      return;
    }

    final String newPassword = newPasswordController.text;
    final String confirmPassword = confirmPasswordController.text;

    debugPrint('━━━━ INPUT VALUES ━━━━');
    debugPrint('newPassword length: ${newPassword.length}');
    debugPrint('confirmPassword length: ${confirmPassword.length}');

    if (newPassword.isEmpty) {
      debugPrint('✗ VALIDATION FAILED: new password is empty');
      _showError('Please enter your new password.');
      return;
    }
    debugPrint('✓ New password validation passed');

    if (newPassword.length < 6) {
      debugPrint(
          '✗ VALIDATION FAILED: password length ${newPassword.length} < 6');
      _showError('Password must be at least 6 characters.');
      return;
    }
    debugPrint('✓ Password length validation passed');

    if (!_isValidPassword(newPassword)) {
      debugPrint(
          '✗ VALIDATION FAILED: password must contain uppercase and lowercase letters');
      _showError(
          'Password must contain at least one uppercase and one lowercase letter.');
      return;
    }
    debugPrint('✓ Password complexity validation passed');

    if (confirmPassword.isEmpty) {
      debugPrint('✗ VALIDATION FAILED: confirm password is empty');
      _showError('Please confirm your password.');
      return;
    }
    debugPrint('✓ Confirm password validation passed');

    if (newPassword != confirmPassword) {
      debugPrint('✗ VALIDATION FAILED: passwords do not match');
      _showError('Passwords do not match.');
      return;
    }
    debugPrint('✓ Password match validation passed');

    debugPrint('\n━━━━ ALL VALIDATIONS PASSED ━━━━');
    isSubmitting.value = true;

    try {
      debugPrint('Creating ResetPasswordRequestModel...');
      debugPrint('  email: \"$_email\"');
      debugPrint(
          '  otp: \"${_otp.substring(0, _otp.length > 3 ? 3 : _otp.length)}...\"');
      debugPrint('  newPassword length: ${newPassword.length}');

      final request = ResetPasswordRequestModel(
        email: _email,
        otp: _otp,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  CALLING _apiService.resetPassword()              ║');
      debugPrint('╚════════════════════════════════════════════════════╝');

      EasyLoading.show(
        status: 'Resetting password...',
        maskType: EasyLoadingMaskType.black,
      );

      final result = await _apiService.resetPassword(request);

      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  ✓✓✓ PASSWORD RESET SUCCESSFUL ✓✓✓               ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('Response message: \"${result.message}\"');

      debugPrint('\nNavigating to Login screen');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed(AppRoute.getLoginscreen());

        // Delay controller disposal to prevent "used after being disposed" error
        Future.delayed(const Duration(milliseconds: 500), () {
          if (Get.isRegistered<ResetPasswordController>()) {
            Get.delete<ResetPasswordController>(force: true);
            debugPrint('Reset Password Controller deleted after navigation');
          }
        });
      });
      debugPrint('✓ Navigation to Login screen completed');
    } catch (e) {
      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  ✗✗✗ EXCEPTION CAUGHT ✗✗✗                         ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      _showError(_normalizeErrorMessage(e));
    } finally {
      debugPrint('\n━━━━ FINALLY BLOCK ━━━━');
      debugPrint(
          'Dismissing EasyLoading and setting isSubmitting.value to false');
      EasyLoading.dismiss();
      isSubmitting.value = false;
      debugPrint('╔════════════════════════════════════════════════════╗');
      debugPrint('║  SUBMIT_RESET_PASSWORD_COMPLETED_END_12345         ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('\n\n');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Reset Failed',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  bool _isValidPassword(String password) {
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasLowercase = password.contains(RegExp(r'[a-z]'));
    return hasUppercase && hasLowercase;
  }

  @override
  void onClose() {
    newPasswordController.clear();
    confirmPasswordController.clear();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
