import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';

void showCalendarOptionPopup({
  required BuildContext context,
  required String title,
  required List<String> options,
  required String selected,
  required ValueChanged<String> onSelect,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      return Container(
        margin: EdgeInsets.all(16.sp),
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: AppColors.uiModalSurface,
          borderRadius: BorderRadius.circular(16.sp),
          boxShadow: [
            BoxShadow(
              color: AppColors.uiModalShadow,
              blurRadius: 12.sp,
              offset: Offset(0, 8.sp),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appBoldStyle(
                      fontSize: 14,
                      lineHeight: 20,
                      color: AppColors.uiTitle,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            SizedBox(height: 8.sp),
            ...options.map((option) {
              final bool isSelected = option == selected;
              return InkWell(
                onTap: () {
                  onSelect(option);
                  Navigator.of(context).pop();
                },
                borderRadius: BorderRadius.circular(10.sp),
                child: Container(
                  width: double.infinity,
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
                  margin: EdgeInsets.only(bottom: 8.sp),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFE7F7F6)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primarybutton
                          : AppColors.uiBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option,
                          style: appSemiBoldStyle(
                            fontSize: 12,
                            lineHeight: 16,
                            color: AppColors.uiBody,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          size: 16.sp,
                          color: AppColors.primarybutton,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      );
    },
  );
}
