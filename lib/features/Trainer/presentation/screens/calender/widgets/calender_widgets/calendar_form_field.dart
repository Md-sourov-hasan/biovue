import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class CalendarFormField extends StatelessWidget {
  final String label;
  final Widget child;

  const CalendarFormField({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            lineHeight: 16,
            color: AppColors.uiMuted,
          ),
        ),
        SizedBox(height: 6.sp),
        child,
      ],
    );
  }
}

class CalendarSelectField extends StatelessWidget {
  final String text;
  final String hintText;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  const CalendarSelectField({
    super.key,
    required this.text,
    required this.hintText,
    this.trailingIcon,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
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
          color: backgroundColor ?? const Color(0xFFEAF7F8),
          borderRadius: BorderRadius.circular(10.sp),
          border: Border.all(color: borderColor ?? const Color(0xFF9ED9D7)),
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
                  color: hasValue
                      ? AppColors.primarybutton
                      : AppColors.uiMuted,
                ),
              ),
            ),
            if (trailingIcon != null)
              Icon(trailingIcon, size: 16.sp, color: AppColors.uiActionIcon),
          ],
        ),
      ),
    );
  }
}

class CalendarTextAreaField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  const CalendarTextAreaField({
    super.key,
    required this.controller,
    required this.hintText,
    this.maxLines = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F8),
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: const Color(0xFF9ED9D7)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: getTextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          lineHeight: 18,
          color: AppColors.uiBody,
        ),
        decoration: InputDecoration(
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: getTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            lineHeight: 18,
            color: AppColors.uiMuted,
          ),
        ),
      ),
    );
  }
}
