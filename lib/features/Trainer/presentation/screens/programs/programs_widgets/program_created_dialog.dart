import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';

Future<void> showProgramCreatedDialog({
  required BuildContext context,
  required String programName,
  required VoidCallback onAssign,
  required VoidCallback onReturn,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        insetPadding: EdgeInsets.all(20.sp),
        backgroundColor: AppColors.uiModalSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.sp),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Align(
              //   alignment: Alignment.topRight,
              //   child: InkWell(
              //     onTap: () => Navigator.of(context).pop(),
              //     borderRadius: BorderRadius.circular(12.sp),
              //     child: Container(
              //       height: 26.sp,
              //       width: 26.sp,
              //       decoration: BoxDecoration(
              //         border: Border.all(color: AppColors.uiBorder),
              //         shape: BoxShape.circle,
              //       ),
              //       child: Icon(
              //         Icons.close,
              //         size: 16.sp,
              //         color: AppColors.uiMuted,
              //       ),
              //     ),
              //   ),
              // ),
              // SizedBox(height: 4.sp),
              Container(
                height: 100.sp,
                width: 100.sp,
                padding: EdgeInsets.all(10.sp),
                child: Lottie.asset('assets/images/Success.json'),
              ),
              SizedBox(height: 12.sp),
              Text(
                'Program Created',
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  lineHeight: 20,
                  color: AppColors.uiTitle,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6.sp),
              Text(
                '"$programName" has been successfully saved to your dashboard.',
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiSubtitle,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.sp),
              // SizedBox(
              //   width: double.infinity,
              //   child: CustomAppButton(
              //     text: 'Assign To Clients',
              //     onPressed: () {
              //       Navigator.of(context).pop();
              //       onAssign();
              //     },
              //     prefixIcon: LucideIcons.userPlus,
              //     suffixIcon: null,
              //     fillColor: AppColors.primarybutton,
              //     textColor: Colors.white,
              //     fontSize: 14,
              //     radious: 10,
              //   ),
              // ),
              // SizedBox(height: 10.sp),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Get.back();
                    onReturn();
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.uiBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.sp),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.sp),
                  ),
                  child: Text(
                    'Return To Programs',
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      lineHeight: 18,
                      color: AppColors.primarybutton,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
