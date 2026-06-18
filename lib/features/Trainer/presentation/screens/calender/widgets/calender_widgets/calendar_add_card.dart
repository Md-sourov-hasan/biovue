import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/utils/constants/colors.dart';

class CalendarAddCard extends StatelessWidget {
  final VoidCallback onTap;

  const CalendarAddCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.sp),
      child: Container(
        height: 64.sp,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.sp),
          border: Border.all(
            color: AppColors.uiBorder,
            style: BorderStyle.solid,
            width: 1.2,
          ),
        ),
        child: Center(
          child: Icon(Icons.add, size: 20.sp, color: AppColors.uiMuted),
        ),
      ),
    );
  }
}
