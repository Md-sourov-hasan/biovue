import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgramInfoBanner extends StatelessWidget {
  final String text;

  const ProgramInfoBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: AppColors.assentmint.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.sp),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.info, size: 16.sp, color: AppColors.primarybutton),
          SizedBox(width: 8.sp),
          Expanded(
            child: Text(
              text,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                lineHeight: 14,
                color: AppColors.primarybutton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
