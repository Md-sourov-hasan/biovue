import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/widgets/app_drawer_components.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsSubscriptionBillingCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final AppDrawerStatusCard? statusCard;

  const SettingsSubscriptionBillingCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.statusCard,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.sp),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.sp),
          border: Border.all(color: const Color(0xFFDCE4F4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 30.sp,
                  height: 30.sp,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F7FC),
                    borderRadius: BorderRadius.circular(10.sp),
                  ),
                  child: Icon(
                    Icons.credit_card_outlined,
                    size: 16.sp,
                    color: AppColors.subtitleGrey,
                  ),
                ),
                SizedBox(width: 10.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: getTextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          lineHeight: 16,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      SizedBox(height: 2.sp),
                      Text(
                        subtitle,
                        style: getTextStyle(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w500,
                          lineHeight: 14,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.sp),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: AppColors.subtitleGrey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
