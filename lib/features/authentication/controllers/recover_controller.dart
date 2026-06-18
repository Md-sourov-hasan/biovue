import 'package:biovue/core/services/recaptcha/recaptcha_service.dart';
import 'package:biovue/features/authentication/data/models/forgot_password_model.dart';
import 'package:biovue/features/authentication/data/services/forgot_password_api_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class RecoverController extends GetxController {
  RecoverController({
    String? initialEmail,
    ForgotPasswordApiService? apiService,
  })  : _initialEmail = initialEmail ?? '',
        _apiService = apiService ?? ForgotPasswordApiService();

  final String _initialEmail;
  final ForgotPasswordApiService _apiService;

  final TextEditingController emailController = TextEditingController();
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    setInitialEmail(_initialEmail);
  }

  void setInitialEmail(String value) {
    final String normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return;
    if (emailController.text.trim() == normalized) return;
    emailController.text = normalized;
  }

  Future<void> submitRecoverPassword() async {
    debugPrint('\n\n');
    debugPrint('╔════════════════════════════════════════════════════╗');
    debugPrint('║  SUBMIT_RECOVER_PASSWORD_CALLED_START_12345         ║');
    debugPrint('╚════════════════════════════════════════════════════╝');
    debugPrint('isSubmitting.value: ${isSubmitting.value}');

    if (isSubmitting.value) {
      debugPrint('Already submitting, returning early');
      return;
    }

    final String email = emailController.text.trim().toLowerCase();

    debugPrint('━━━━ INPUT VALUES ━━━━');
    debugPrint('email: "$email"');

    if (!GetUtils.isEmail(email)) {
      debugPrint('✗ VALIDATION FAILED: invalid email format - "$email"');
      _showError('Please enter a valid email address.');
      return;
    }
    debugPrint('✓ Email validation passed');

    debugPrint('\n━━━━ ALL VALIDATIONS PASSED ━━━━');
    isSubmitting.value = true;

    try {
      final recaptcha =
          await RecaptchaService.createPayload(action: 'forgot_password');

      debugPrint('Creating ForgotPasswordRequestModel...');
      debugPrint('  email: "$email"');

      final request = ForgotPasswordRequestModel(
        email: email,
        recaptcha: recaptcha,
      );

      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  CALLING _apiService.sendResetCode()              ║');
      debugPrint('╚════════════════════════════════════════════════════╝');

      EasyLoading.show(
        status: 'Sending reset code...',
        maskType: EasyLoadingMaskType.black,
      );

      final result = await _apiService.sendResetCode(request);

      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  ✓✓✓ RESET CODE SENT SUCCESSFULLY ✓✓✓            ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('Response message: "${result.message}"');

      // Extract data from response
      debugPrint('\n━━━━ EXTRACTING RESPONSE DATA ━━━━');
      final String otpEmail = (result.data?.email ?? '').trim().isNotEmpty
          ? (result.data?.email ?? '').trim()
          : email;
      final int otpLength = (result.data?.otpLength ?? 5).clamp(4, 8).toInt();

      debugPrint('Extracted email: \"$otpEmail\"');
      debugPrint('Extracted otpLength: $otpLength');

      debugPrint('\nNavigating to OTP Screen');
      Get.toNamed(
        AppRoute.getOtpScreen(),
        arguments: <String, dynamic>{
          'email': otpEmail,
          'otp_length': otpLength,
          'is_password_recovery': true,
        },
      );
      debugPrint('✓ Navigation to OTP Screen completed');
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
      debugPrint('║  SUBMIT_RECOVER_PASSWORD_COMPLETED_END_12345       ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('\n\n');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Recover Failed',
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

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
