import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class CalendarActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;

  const CalendarActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.sp),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.sp, color: AppColors.primarybutton),
            SizedBox(width: 6.sp),
            Text(
              label,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
