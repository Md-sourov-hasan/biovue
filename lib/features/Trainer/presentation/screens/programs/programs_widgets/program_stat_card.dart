import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';

class ProgramStatCard extends StatelessWidget {
  final ProgramStat item;

  const ProgramStatCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.sp),
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.uiCardShadow,
            blurRadius: 10.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42.sp,
            height: 42.sp,
            decoration: BoxDecoration(
              color: AppColors.assentmint.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.sp),
            ),
            child: Icon(
              item.icon,
              color: AppColors.primarybutton,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.value.toString(),
                  style: getTextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    lineHeight: 24,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  item.title,
                  style: getTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    lineHeight: 20,
                    color: AppColors.uiTitle,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  item.subtitle,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    lineHeight: 16,
                    color: AppColors.uiSubtitle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
