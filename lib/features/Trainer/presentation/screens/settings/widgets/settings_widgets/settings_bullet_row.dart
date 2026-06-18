import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsBulletRow extends StatelessWidget {
  final String text;

  const SettingsBulletRow({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18.sp,
          height: 18.sp,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0F0),
            borderRadius: BorderRadius.circular(6.sp),
          ),
          child: Icon(Icons.check, size: 12.sp, color: AppColors.primarybutton),
        ),
        SizedBox(width: 8.sp),
        Expanded(
          child: Text(
            text,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              lineHeight: 14,
              color: AppColors.uiBody,
            ),
          ),
        ),
      ],
    );
  }
}
