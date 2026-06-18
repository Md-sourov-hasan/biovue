import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgramFormField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool uppercase;

  const ProgramFormField({
    super.key,
    required this.label,
    required this.child,
    this.uppercase = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelText = uppercase ? label.toUpperCase() : label;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelText,
            style: getTextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              lineHeight: 16,
              color: AppColors.uiTitle,
            ).copyWith(letterSpacing: uppercase ? 0.4 : null),
          ),
          SizedBox(height: 6.sp),
          child,
        ],
      ),
    );
  }
}

class ProgramTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  const ProgramTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            lineHeight: 16,
            color: AppColors.uiMuted,
          ),
        ),
        style: getTextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          lineHeight: 16,
          color: AppColors.uiBody,
        ),
      ),
    );
  }
}

class ProgramDropdownField extends StatelessWidget {
  final String? value;
  final String hint;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const ProgramDropdownField({
    super.key,
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: Colors.white,
          value: value,
          isExpanded: true,
          icon: Icon(LucideIcons.chevronDown, size: 16.sp),
          hint: Text(
            hint,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
          items: options
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text(
                    option,
                    style: getTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      lineHeight: 16,
                      color: AppColors.uiBody,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}
