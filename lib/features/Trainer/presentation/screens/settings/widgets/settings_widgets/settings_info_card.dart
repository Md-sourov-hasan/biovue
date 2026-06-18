import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsInfoCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final List<String> details;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SettingsInfoCard({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.details = const <String>[],
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    // final List<String> visibleDetails = details
    //     .map((detail) => detail.trim())
    //     .where((detail) => detail.isNotEmpty)
    //     .toList();

    return Container(
      padding: EdgeInsets.only(top: 7.sp, bottom: 6.sp, left: 8.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: AppColors.uiBody,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  subtitle,
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    lineHeight: 15,
                    color: AppColors.uiMuted,
                  ),
                ),
                // if (visibleDetails.isNotEmpty) SizedBox(height: 6.sp),
                // if (visibleDetails.isNotEmpty)
                //   ...visibleDetails.map(
                //     (detail) => Padding(
                //       padding: EdgeInsets.only(bottom: 3.sp),
                //       child: Text(
                //         detail,
                //         style: getTextStyle(
                //           fontSize: 10.5,
                //           fontWeight: FontWeight.w500,
                //           lineHeight: 15,
                //           color: AppColors.uiBody,
                //         ),
                //       ),
                //     ),
                //   ),
              ],
            ),
          ),
          if ((actionLabel ?? '').trim().isNotEmpty)
            IconButton(
              onPressed: onActionTap,
              icon: Icon(
                Icons.chevron_right_rounded,
                size: 18.sp,
                color: AppColors.subtitleGrey,
              ),
            )
        ],
      ),
    );
  }
}
