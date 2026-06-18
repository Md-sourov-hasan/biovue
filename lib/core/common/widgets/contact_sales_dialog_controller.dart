import 'package:biovue/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class ContactSalesDialogController extends GetxController {
  ContactSalesDialogController({
    String initialEmail = '',
    String initialMessage = '',
  })  : _initialEmail = initialEmail.trim(),
        _initialMessage = initialMessage.trim();

  final String _initialEmail;
  final String _initialMessage;
  final NetworkCaller _networkCaller = NetworkCaller();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final RxBool isSubmitting = false.obs;
  final RxString emailText = ''.obs;
  final RxString messageText = ''.obs;

  late final TextEditingController emailController;
  late final TextEditingController messageController;

  bool get isEnabled =>
      emailText.value.trim().isNotEmpty &&
      messageText.value.trim().isNotEmpty &&
      !isSubmitting.value;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController(text: _initialEmail);
    messageController = TextEditingController(text: _initialMessage);
    emailText.value = _initialEmail;
    messageText.value = _initialMessage;
    emailController.addListener(_syncEmailText);
    messageController.addListener(_syncMessageText);
  }

  @override
  void onClose() {
    emailController.removeListener(_syncEmailText);
    messageController.removeListener(_syncMessageText);
    emailController.dispose();
    messageController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email is required.';
    }
    if (!GetUtils.isEmail(text)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? validateMessage(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please describe your request.';
    }
    return null;
  }

  Future<void> submit() async {
    final FormState? form = formKey.currentState;
    if (form == null || !form.validate() || isSubmitting.value) {
      return;
    }

    isSubmitting.value = true;
    try {
      final recaptcha =
          await RecaptchaService.createPayload(action: 'contact_sales');

      final response = await _networkCaller.postRequest(
        ApiEndpoints.contactSales,
        body: RecaptchaPayload.appendTo(
          <String, dynamic>{
            'email': emailController.text.trim(),
            'message': messageController.text.trim(),
          },
          recaptcha,
        ),
        token: _authorizationToken,
        timeoutSeconds: 90,
      );

      if (!response.isSuccess) {
        debugPrint(
          'Contact sales failed: ${response.errorMessage} | '
          'status=${response.statusCode} | data=${response.responseData}',
        );
        EasyLoading.showError(
          response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Something went wrong',
        );
        return;
      }

      closeDialog(result: true);
      EasyLoading.showSuccess(
        'Submitted. Our sales team will contact you.',
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Contact sales exception: $e');
      EasyLoading.showError('Failed to submit request: $e');
    } finally {
      if (!isClosed) {
        isSubmitting.value = false;
      }
    }
  }

  void closeDialog({bool result = false}) {
    if (isSubmitting.value && !result) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    if (Get.isDialogOpen ?? false) {
      Get.back<bool>(result: result);
    }
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }
    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  void _syncEmailText() {
    emailText.value = emailController.text;
  }

  void _syncMessageText() {
    messageText.value = messageController.text;
  }
}
