import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/profile_setting_variables.dart';

class ProfileSettingInputField extends StatelessWidget {
  const ProfileSettingInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.isObscured = false,
    this.onToggleObscure,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final int maxLines;
  final bool readOnly;
  final bool isObscured;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    final bool isMultiLine = maxLines > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ProfileSettingVariables.bodyColor,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          obscureText: onToggleObscure != null ? isObscured : false,
          maxLines: isMultiLine ? maxLines : 1,
          minLines: isMultiLine ? maxLines : 1,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: ProfileSettingVariables.bodyColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: ProfileSettingVariables.inputHintColor,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: isMultiLine ? 12.h : 10.h,
            ),
            filled: readOnly,
            fillColor: const Color(0xFFF7F8FA),
            suffixIcon: onToggleObscure == null
                ? null
                : IconButton(
                    onPressed: onToggleObscure,
                    icon: Icon(
                      isObscured ? Icons.visibility_outlined : Icons.visibility,
                      size: 21.sp,
                      color: ProfileSettingVariables.subtitleColor,
                    ),
                  ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                ProfileSettingVariables.inputRadius,
              ),
              borderSide: const BorderSide(
                color: ProfileSettingVariables.borderColor,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                ProfileSettingVariables.inputRadius,
              ),
              borderSide: const BorderSide(
                color: ProfileSettingVariables.borderColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                ProfileSettingVariables.inputRadius,
              ),
              borderSide: const BorderSide(
                color: ProfileSettingVariables.cameraIconColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
