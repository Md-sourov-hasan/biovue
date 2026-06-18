import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class CalendarOptionCard extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CalendarOptionCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = selected ? const Color(0xFFDDF2F1) : Colors.white;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.sp),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.sp),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10.sp),
          border: Border.all(color: const Color(0xFF9ED9D7)),
        ),
        child: Center(
          child: Text(
            label,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.primarybutton,
            ),
          ),
        ),
      ),
    );
  }
}
