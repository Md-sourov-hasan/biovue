import 'package:biovue/features/profile_setting/data/profile_setting_models.dart';
import 'package:biovue/features/profile_setting/data/profile_setting_variables.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileSettingPasswordController {
  ProfileSettingPasswordController() {
    _obscureStates.addAll(
      <String, bool>{
        ProfileSettingVariables.currentPasswordKey: true,
        ProfileSettingVariables.newPasswordKey: true,
        ProfileSettingVariables.confirmPasswordKey: true,
      },
    );
  }

  final RxMap<String, bool> _obscureStates = <String, bool>{}.obs;

  bool isObscured(String key) => _obscureStates[key] ?? true;

  void toggleObscure(String key) {
    _obscureStates[key] = !(_obscureStates[key] ?? true);
  }

  bool hasChanges(Map<String, String> values) {
    return (values[ProfileSettingVariables.currentPasswordKey] ?? '')
            .isNotEmpty ||
        (values[ProfileSettingVariables.newPasswordKey] ?? '').isNotEmpty ||
        (values[ProfileSettingVariables.confirmPasswordKey] ?? '').isNotEmpty;
  }

  String? validate(Map<String, String> values) {
    final String currentPassword =
        values[ProfileSettingVariables.currentPasswordKey] ?? '';
    final String newPassword =
        values[ProfileSettingVariables.newPasswordKey] ?? '';
    final String confirmPassword =
        values[ProfileSettingVariables.confirmPasswordKey] ?? '';

    if (currentPassword.isEmpty) {
      return 'Current password is required.';
    }

    if (newPassword.isEmpty) {
      return 'New password is required.';
    }

    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters.';
    }

    if (confirmPassword.isEmpty) {
      return 'Confirm password is required.';
    }

    if (newPassword != confirmPassword) {
      return 'New password and confirm password do not match.';
    }

    return null;
  }

  ChangePasswordRequestModel buildRequest(Map<String, String> values) {
    return ChangePasswordRequestModel(
      currentPassword: values[ProfileSettingVariables.currentPasswordKey] ?? '',
      newPassword: values[ProfileSettingVariables.newPasswordKey] ?? '',
      confirmPassword: values[ProfileSettingVariables.confirmPasswordKey] ?? '',
    );
  }

  void clearFields(Map<String, TextEditingController> controllers) {
    controllers[ProfileSettingVariables.currentPasswordKey]?.clear();
    controllers[ProfileSettingVariables.newPasswordKey]?.clear();
    controllers[ProfileSettingVariables.confirmPasswordKey]?.clear();
  }
}
