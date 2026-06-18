import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgramSelectableTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheckbox;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedBorderColor;

  const ProgramSelectableTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheckbox = false,
    this.selectedColor,
    this.unselectedColor,
    this.selectedBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.sp),
        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
        decoration: BoxDecoration(
          color: selected
              ? (selectedColor ?? AppColors.assentmint)
              : (unselectedColor ?? Colors.white),
          borderRadius: BorderRadius.circular(10.sp),
          // border: Border.all(
          //   color: selected
          //       ? (selectedBorderColor ?? AppColors.primarybutton)
          //       : AppColors.uiBorder,
          // ),
        ),
        child: Row(
          children: [
            if (showCheckbox) ...[
              Container(
                width: 16.sp,
                height: 16.sp,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primarybutton : Colors.transparent,
                  borderRadius: BorderRadius.circular(4.sp),
                  border: Border.all(color: AppColors.uiBorder),
                ),
                child: selected
                    ? Icon(Icons.check, size: 12.sp, color: Colors.white)
                    : null,
              ),
              SizedBox(width: 8.sp),
            ],
            Expanded(
              child: Text(
                label,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  lineHeight: 16,
                  color: AppColors.uiBody,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
