import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsSelectField extends StatelessWidget {
  final String text;
  final String hintText;
  final IconData trailingIcon;
  final VoidCallback? onTap;

  const SettingsSelectField({
    super.key,
    required this.text,
    required this.hintText,
    required this.trailingIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValue = text.trim().isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.sp),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF7F8),
          borderRadius: BorderRadius.circular(10.sp),
          border: Border.all(color: const Color(0xFF9ED9D7)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hasValue ? text : hintText,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  lineHeight: 16,
                  color: hasValue ? AppColors.primarybutton : AppColors.uiMuted,
                ),
              ),
            ),
            SizedBox(width: 8.sp),
            Icon(
              trailingIcon,
              size: 18.sp,
              color: AppColors.primarybutton,
            ),
          ],
        ),
      ),
    );
  }
}
