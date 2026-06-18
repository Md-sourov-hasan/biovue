import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgramStepScaffold extends StatelessWidget {
  final String stepLabel;
  final String title;
  final String subtitle;
  final Widget body;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onCancel;
  final String nextLabel;
  final bool isNextLoading;

  const ProgramStepScaffold({
    super.key,
    required this.stepLabel,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.onBack,
    required this.onNext,
    required this.onCancel,
    this.nextLabel = 'Next',
    this.isNextLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(LucideIcons.chevronLeft, size: 22.sp),
                color: AppColors.uiTitle,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              SizedBox(height: 8.sp),
              Text(
                stepLabel,
                style: getTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  lineHeight: 20,
                  color: AppColors.uiTitle,
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                title,
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  lineHeight: 18,
                  color: AppColors.uiSubtitle,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                SizedBox(height: 8.sp),
                Text(
                  subtitle,
                  style: getTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    lineHeight: 18,
                    color: AppColors.uiTitle,
                  ),
                ),
              ],
              SizedBox(height: 14.sp),
              body,
              SizedBox(height: 18.sp),
              SizedBox(
                width: double.infinity,
                child: CustomAppButton(
                  text: nextLabel,
                  onPressed: isNextLoading ? () {} : onNext,
                  prefixIcon: null,
                  suffixIcon: null,
                  fillColor: AppColors.primarybutton,
                  textColor: Colors.white,
                  fontSize: 14.sp,
                  radious: 10,
                ),
              ),
              SizedBox(height: 10.sp),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.uiBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.sp),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.sp),
                  ),
                  child: Text(
                    'Cancel',
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      lineHeight: 18,
                      color: AppColors.uiTitle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
