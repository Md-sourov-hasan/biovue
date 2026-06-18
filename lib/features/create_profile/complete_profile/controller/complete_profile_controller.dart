import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class CompleteProfileController extends GetxController {
  final RxBool isLoading = false.obs;

  String get pageTitle       => 'Complete Your Profile';
  String get pageSubtitle    =>
      'Please complete your health profile to access your personalized dashboard';
  String get buttonLabel     => 'Start Onboarding';
  String get buttonLoadingLabel => 'Loading...';

  Future<void> onStartOnboarding() async {
    if (isLoading.value) {
      return;
    }

    isLoading.value = true;

    try {
      EasyLoading.show(
        status: 'Loading...',
        maskType: EasyLoadingMaskType.black,
      );
      await Future.delayed(const Duration(milliseconds: 800));

      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          EasyLoading.showSuccess('Let’s get your profile set up.');
          Get.offAndToNamed('/stepOneScreen');
        } catch (_) {
          _showError('We could not open onboarding. Please try again.');
        }
      });
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      EasyLoading.dismiss();
      isLoading.value = false;
    }
  }

  void _showError(String message) {
    EasyLoading.showError(message);
  }

  @override
  void onClose() {
    super.onClose();
  }
}
