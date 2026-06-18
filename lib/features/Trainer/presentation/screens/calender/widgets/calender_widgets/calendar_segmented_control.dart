import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class CalendarSegmentedControl extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;

  const CalendarSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final bool isActive = option == selected;
          return GestureDetector(
            onTap: () => onChanged(option),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primarybutton : Colors.transparent,
                borderRadius: BorderRadius.circular(10.sp),
              ),
              child: Text(
                option,
                style: getTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  lineHeight: 14,
                  color: isActive ? Colors.white : AppColors.uiBody,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
