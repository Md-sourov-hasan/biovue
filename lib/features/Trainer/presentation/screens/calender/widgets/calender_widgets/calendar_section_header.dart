import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class CalendarSectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const CalendarSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            lineHeight: 26,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 4.sp),
        Text(
          subtitle,
          style: getTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            lineHeight: 18,
            color: AppColors.uiSubtitle,
          ),
        ),
      ],
    );
  }
}
