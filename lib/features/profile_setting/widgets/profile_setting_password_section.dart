import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controller/profile_setting_controller.dart';
import '../data/profile_setting_variables.dart';
import 'profile_setting_input_field.dart';
import 'profile_setting_section_card.dart';

class ProfileSettingPasswordSection extends StatelessWidget {
  const ProfileSettingPasswordSection({
    super.key,
    required this.controller,
  });

  final ProfileSettingController controller;

  @override
  Widget build(BuildContext context) {
    return ProfileSettingSectionCard(
      title: ProfileSettingVariables.passwordSectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Leave these fields empty if you do not want to update your password.',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: ProfileSettingVariables.subtitleColor,
            ),
          ),
          SizedBox(height: 14.h),
          ...List<Widget>.generate(_passwordFields.length, (int index) {
            final _PasswordFieldConfig field = _passwordFields[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == _passwordFields.length - 1 ? 0 : 12.h,
              ),
              child: Obx(
                () => ProfileSettingInputField(
                  label: field.label,
                  hint: field.hint,
                  controller: controller.controllerOf(field.key),
                  keyboardType: TextInputType.text,
                  isObscured:
                      controller.passwordController.isObscured(field.key),
                  onToggleObscure: () =>
                      controller.passwordController.toggleObscure(field.key),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PasswordFieldConfig {
  const _PasswordFieldConfig({
    required this.key,
    required this.label,
    required this.hint,
  });

  final String key;
  final String label;
  final String hint;
}

const List<_PasswordFieldConfig> _passwordFields = <_PasswordFieldConfig>[
  _PasswordFieldConfig(
    key: ProfileSettingVariables.currentPasswordKey,
    label: 'Current Password',
    hint: 'Enter current password',
  ),
  _PasswordFieldConfig(
    key: ProfileSettingVariables.newPasswordKey,
    label: 'New Password',
    hint: 'Enter new password',
  ),
  _PasswordFieldConfig(
    key: ProfileSettingVariables.confirmPasswordKey,
    label: 'Confirm New Password',
    hint: 'Re-enter new password',
  ),
];
