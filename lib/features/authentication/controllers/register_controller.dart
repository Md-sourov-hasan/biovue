import 'package:biovue/core/services/recaptcha/recaptcha_service.dart';
import 'package:biovue/features/authentication/data/models/register_model.dart';
import 'package:biovue/features/authentication/data/services/register_api_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class RegisterController extends GetxController {
  RegisterController({RegisterApiService? apiService})
      : _apiService = apiService ?? RegisterApiService();

  final RegisterApiService _apiService;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool agreed = false.obs;
  final RxBool hidePassword = true.obs;
  final RxBool hideConfirmPassword = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxString selectedRole = 'professional'.obs;
  final RxString selectedUserType = 'professional'.obs;
  final RxString selectedAccountTypeLabel = 'Business'.obs;
  final Rxn<RegisterProfessionOption> selectedProfession =
      Rxn<RegisterProfessionOption>();

  final List<RegisterProfessionOption> professionOptions =
      const <RegisterProfessionOption>[
    RegisterProfessionOption(label: 'Trainer', apiValue: 'trainer_coach'),
    RegisterProfessionOption(label: 'Nutrition', apiValue: 'nutritionist'),
    RegisterProfessionOption(
      label: 'Supplement Supplier',
      apiValue: 'supplement_supplier',
    ),
  ];

  String? get selectedProfessionLabel => selectedProfession.value?.label;
  bool get isProfessionalAccount => selectedRole.value == 'professional';

  @override
  void onInit() {
    super.onInit();
    applyRouteArguments(Get.arguments);
  }

  void applyRouteArguments(dynamic args) {
    if (args is! Map<String, dynamic>) {
      return;
    }

    final String nextRole =
        (args['role'] ?? selectedRole.value).toString().toLowerCase().trim();
    final String nextUserType =
        (args['user_type'] ?? nextRole).toString().toLowerCase().trim();
    final String nextAccountType =
        (args['account_type'] ?? selectedAccountTypeLabel.value).toString();

    selectedRole.value = nextRole;
    selectedUserType.value = nextUserType;
    selectedAccountTypeLabel.value = nextAccountType;

    if (!isProfessionalAccount) {
      selectedProfession.value = null;
    }
  }

  void toggleAgreed(bool value) {
    agreed.value = value;
  }

  void togglePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  void toggleConfirmVisibility() {
    hideConfirmPassword.value = !hideConfirmPassword.value;
  }

  void selectProfession(String? label) {
    if (label == null) return;
    selectedProfession.value =
        professionOptions.firstWhereOrNull((option) => option.label == label);
  }

  Future<void> submitRegistration() async {
    print('\n\n');
    print('╔════════════════════════════════════════════════════╗');
    print('║  SUBMIT_REGISTRATION_CALLED_START_12345            ║');
    print('╚════════════════════════════════════════════════════╝');
    print('isSubmitting.value: ${isSubmitting.value}');

    if (isSubmitting.value) {
      print('Already submitting, returning early');
      return;
    }

    final String name = nameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text;
    final String confirmPassword = confirmPasswordController.text;

    print('━━━━ INPUT VALUES ━━━━');
    print('name: "$name" (isEmpty: ${name.isEmpty})');
    print('email: "$email"');
    print('password length: ${password.length}');
    print('confirmPassword length: ${confirmPassword.length}');

    if (name.isEmpty) {
      print('✗ VALIDATION FAILED: name is empty');
      _showError('Please enter your full name.');
      return;
    }
    print('✓ Name validation passed');

    if (!GetUtils.isEmail(email)) {
      print('✗ VALIDATION FAILED: invalid email format - "$email"');
      _showError('Please enter a valid email address.');
      return;
    }
    print('✓ Email validation passed');

    if (password.length < 6) {
      print('✗ VALIDATION FAILED: password length ${password.length} < 6');
      _showError('Password must be at least 6 characters.');
      return;
    }
    print('✓ Password length validation passed');

    if (password != confirmPassword) {
      print('✗ VALIDATION FAILED: password and confirmPassword do not match');
      _showError('Password and confirm password do not match.');
      return;
    }
    print('✓ Password match validation passed');

    print('isProfessionalAccount: $isProfessionalAccount');
    print('selectedProfession.value: ${selectedProfession.value}');

    if (isProfessionalAccount && selectedProfession.value == null) {
      print(
          '✗ VALIDATION FAILED: professional account with no profession selected');
      _showError('Please select profession type.');
      return;
    }
    print('✓ Profession validation passed');

    print('agreed.value: ${agreed.value}');

    if (!agreed.value) {
      print('✗ VALIDATION FAILED: terms not agreed');
      _showError('Please agree to Terms & Privacy Policy.');
      return;
    }
    print('✓ Terms agreement validation passed');

    print('\n━━━━ ALL VALIDATIONS PASSED ━━━━');
    isSubmitting.value = true;

    try {
      final recaptcha =
          await RecaptchaService.createPayload(action: 'register');

      print('Creating RegisterRequestModel...');
      print('  name: "$name"');
      print('  email: "$email"');
      print('  role: "${selectedRole.value}"');
      print('  userType: "${selectedUserType.value}"');
      print(
          '  professionType: "${isProfessionalAccount ? selectedProfession.value?.apiValue : null}"');
      print('  termsAccepted: ${agreed.value}');

      final request = RegisterRequestModel(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        role: selectedRole.value,
        userType: selectedUserType.value,
        professionType:
            isProfessionalAccount ? selectedProfession.value?.apiValue : null,
        termsAccepted: agreed.value,
        recaptcha: recaptcha,
      );

      print('\n╔════════════════════════════════════════════════════╗');
      print('║  CALLING _apiService.register()                   ║');
      print('╚════════════════════════════════════════════════════╝');

      EasyLoading.show(
        status: 'Creating account...',
        maskType: EasyLoadingMaskType.black,
      );

      final result = await _apiService.register(request);

      print('\n╔════════════════════════════════════════════════════╗');
      print('║  ✓✓✓ API CALL SUCCESSFUL ✓✓✓                      ║');
      print('╚════════════════════════════════════════════════════╝');
      print('Response message: "${result.message}"');
      print('Response data email: "${result.data?.email}"');

      Get.snackbar(
        'Success',
        result.message,
        snackPosition: SnackPosition.BOTTOM,
      );

      final String emailToPass =
          result.data?.email.isNotEmpty == true ? result.data!.email : email;
      print('Navigating to OTP screen with email: "$emailToPass"');

      Get.toNamed(
        AppRoute.getOtpScreen(),
        arguments: <String, dynamic>{
          'email': emailToPass,
        },
      );

      print('✓ Navigation to OTP screen completed');
    } catch (e) {
      print('\n╔════════════════════════════════════════════════════╗');
      print('║  ✗✗✗ EXCEPTION CAUGHT ✗✗✗                         ║');
      print('╚════════════════════════════════════════════════════╝');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      print('Stack trace: ${StackTrace.current}');
      _showError(_normalizeErrorMessage(e));
    } finally {
      print('\n━━━━ FINALLY BLOCK ━━━━');
      print('Dismissing EasyLoading and setting isSubmitting.value to false');
      EasyLoading.dismiss();
      isSubmitting.value = false;
      print('╔════════════════════════════════════════════════════╗');
      print('║  SUBMIT_REGISTRATION_COMPLETED_END_12345           ║');
      print('╚════════════════════════════════════════════════════╝');
      print('\n\n');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Registration Failed',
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
