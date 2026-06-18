import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

Future<void> showComingSoonDialog({
  String title = 'Feature Upgrade Coming Soon',
  String message =
      'This section is still being upgraded. We will launch the nutritionist experience soon.',
  String buttonLabel = 'Got it',
}) {
  return Get.dialog<void>(
    Dialog(
      insetPadding: EdgeInsets.all(20.sp),
      backgroundColor: AppColors.uiModalSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.sp),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 22.sp,
                  height: 22.sp,
                  decoration: BoxDecoration(
                    color: AppColors.uiHighlightBg,
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(color: AppColors.uiHighlightBorder),
                  ),
                  child: Icon(
                    Icons.auto_awesome_outlined,
                    size: 12.sp,
                    color: AppColors.uiHighlightText,
                  ),
                ),
                SizedBox(width: 10.sp),
                Expanded(
                  child: Text(
                    title,
                    style: getTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      lineHeight: 22,
                      color: AppColors.uiTitle,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.sp),
            Text(
              message,
              style: getTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                lineHeight: 18,
                color: AppColors.uiBody,
              ),
            ),
            SizedBox(height: 16.sp),
            SizedBox(
              width: double.infinity,
              child: InkWell(
                onTap: () => Get.back<void>(),
                borderRadius: BorderRadius.circular(12.sp),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.sp),
                  decoration: BoxDecoration(
                    color: AppColors.primarybutton,
                    borderRadius: BorderRadius.circular(12.sp),
                  ),
                  child: Text(
                    buttonLabel,
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      lineHeight: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    barrierDismissible: true,
  );
}
