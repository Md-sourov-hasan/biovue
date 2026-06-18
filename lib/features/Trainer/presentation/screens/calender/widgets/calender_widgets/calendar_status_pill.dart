import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';

class CalendarStatusPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const CalendarStatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 4.sp),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20.sp),
      ),
      child: Text(
        label,
        style: getTextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          lineHeight: 12,
          color: textColor,
        ),
      ),
    );
  }
}
