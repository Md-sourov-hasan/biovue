import 'package:biovue/features/authentication/data/models/verify_otp_model.dart';
import 'package:biovue/features/authentication/data/services/otp_api_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class OtpController extends GetxController {
  OtpController({
    this.length = 5,
    String? initialEmail,
    OtpApiService? apiService,
  })  : _initialEmail = initialEmail ?? '',
        _apiService = apiService ?? OtpApiService();

  final int length;
  final String _initialEmail;
  final OtpApiService _apiService;

  late final List<TextEditingController> controllers;
  late final List<FocusNode> focusNodes;

  final RxInt focusedIndex = 0.obs;
  final RxString email = ''.obs;
  final RxBool isVerifying = false.obs;

  late bool _isPasswordRecovery;

  String get code => controllers.map((c) => c.text.trim()).join();

  @override
  void onInit() {
    super.onInit();
    email.value = _initialEmail;

    // Check if this is password recovery flow
    final dynamic args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _isPasswordRecovery = args['is_password_recovery'] ?? false;
      debugPrint(
          'OTP initialized for ${_isPasswordRecovery ? 'password recovery' : 'registration'} flow');
    } else {
      _isPasswordRecovery = false;
    }

    controllers = List.generate(length, (_) => TextEditingController());
    focusNodes = List.generate(length, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (node.hasFocus) {
          focusedIndex.value = index;
        }
      });
      return node;
    });
  }

  void setEmail(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return;
    email.value = normalized;
  }

  void onChanged(int index, String value) {
    if (value.isEmpty) {
      if (index > 0) {
        focusNodes[index - 1].requestFocus();
      }
      return;
    }

    final char = value.substring(value.length - 1);
    controllers[index].text = char;
    controllers[index].selection = TextSelection.collapsed(offset: char.length);

    if (index < length - 1) {
      focusNodes[index + 1].requestFocus();
    } else {
      focusNodes[index].unfocus();
    }
  }

  Future<void> verifySubmittedOtp() async {
    debugPrint('\n\n');
    debugPrint('╔════════════════════════════════════════════════════╗');
    debugPrint('║  VERIFY_OTP_CALLED_START_12345                     ║');
    debugPrint('╚════════════════════════════════════════════════════╝');
    debugPrint('=== verifySubmittedOtp() called ===');
    debugPrint('isVerifying.value: ${isVerifying.value}');

    if (isVerifying.value) {
      debugPrint('Already verifying, returning early');
      return;
    }

    final otpCode = code.trim();
    final emailAddress = email.value.trim().toLowerCase();

    debugPrint('━━━━ INPUT VALUES ━━━━');
    debugPrint(
        'otpCode: "$otpCode" (length: ${otpCode.length}, expected: $length)');
    debugPrint(
        'emailAddress: "$emailAddress" (isEmpty: ${emailAddress.isEmpty})');

    if (emailAddress.isEmpty) {
      debugPrint('✗ VALIDATION FAILED: email is missing');
      _showError('Email is missing. Please register again.');
      return;
    }
    debugPrint('✓ Email validation passed');

    if (otpCode.length != length) {
      debugPrint(
          '✗ VALIDATION FAILED: OTP length ${otpCode.length} != $length');
      _showError('Please enter the full $length digit OTP code.');
      return;
    }
    debugPrint('✓ OTP length validation passed');

    debugPrint('\n━━━━ ALL VALIDATIONS PASSED ━━━━');
    isVerifying.value = true;

    try {
      debugPrint('Creating VerifyOtpRequestModel...');
      debugPrint('  email: "$emailAddress"');
      debugPrint('  otp: "$otpCode"');

      final request = VerifyOtpRequestModel(
        email: emailAddress,
        otp: otpCode,
      );

      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  CALLING _apiService.verifyOtp()                  ║');
      debugPrint('╚════════════════════════════════════════════════════╝');

      EasyLoading.show(
        status: 'Verifying OTP...',
        maskType: EasyLoadingMaskType.black,
      );

      final result = await _apiService.verifyOtp(request);

      debugPrint('\n╔════════════════════════════════════════════════════╗');
      debugPrint('║  ✓✓✓ OTP VERIFICATION SUCCESSFUL ✓✓✓             ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('Response message: "${result.message}"');

      Get.snackbar(
        'Verified',
        result.message,
        snackPosition: SnackPosition.BOTTOM,
      );

      debugPrint(
          'OTP verified successfully, deleting controller and navigating...');

      if (_isPasswordRecovery) {
        debugPrint(
            'Password recovery flow detected, navigating to Reset Password screen');
        Get.offAllNamed(
          AppRoute.getResetPasswordScreen(),
          arguments: <String, dynamic>{
            'email': email.value,
            'otp': code,
          },
        );
      } else {
        debugPrint('Registration flow detected, navigating to Login screen');
        Get.offAllNamed(AppRoute.getLoginscreen());
      }

      debugPrint('✓ Navigation completed');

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
          'Dismissing EasyLoading and setting isVerifying.value to false');
      EasyLoading.dismiss();
      isVerifying.value = false;
      debugPrint('╔════════════════════════════════════════════════════╗');
      debugPrint('║  VERIFY_OTP_COMPLETED_END_12345                    ║');
      debugPrint('╚════════════════════════════════════════════════════╝');
      debugPrint('\n\n');
    }
  }

  List<TextInputFormatter> get formatters => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(1),
      ];

  void _showError(String message) {
    Get.snackbar(
      'OTP Verification Failed',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  String _normalizeErrorMessage(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  @override
  void onClose() {
    debugPrint('Disposing OTP Controllers...');
    try {
      for (final c in controllers) {
        try {
          c.dispose();
        } catch (e) {
          debugPrint('Error disposing TextEditingController: $e');
        }
      }
      for (final n in focusNodes) {
        try {
          n.dispose();
        } catch (e) {
          debugPrint('Error disposing FocusNode: $e');
        }
      }
    } catch (e) {
      debugPrint('Error during controller cleanup: $e');
    }
    super.onClose();
    debugPrint('OTP Controllers disposed successfully');
  }
}
