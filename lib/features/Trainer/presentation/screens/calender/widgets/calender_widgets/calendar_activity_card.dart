import 'package:biovue/features/Landingpage/home/models/calender_activity.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_status_pill.dart';

class CalendarActivityCard extends StatelessWidget {
  final CalendarActivity activity;
  final VoidCallback onTap;

  const CalendarActivityCard({
    super.key,
    required this.activity,
    required this.onTap,
  });

  Color get _statusBg {
    switch (activity.status.toLowerCase()) {
      case 'missed':
        return const Color(0xFFFDE8E8);
      case 'upcoming':
        return const Color(0xFFE7F7EE);
      default:
        return const Color(0xFFEFF4F9);
    }
  }

  Color get _statusText {
    switch (activity.status.toLowerCase()) {
      case 'missed':
        return const Color(0xFFE03131);
      case 'upcoming':
        return const Color(0xFF2EAD6B);
      default:
        return AppColors.uiMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.sp),
      child: Container(
        padding: EdgeInsets.all(12.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(
            Radius.circular(14.sp),
          ),
          border: Border(
            left: BorderSide(color: AppColors.primarybutton, width: 6.sp),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.uiCardShadow,
              blurRadius: 10.sp,
              offset: Offset(0, 6.sp),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container(
            //   width: 6.sp,
            //   height: 54.sp,
            //   decoration: BoxDecoration(
            //     color: AppColors.primarybutton,
            //     borderRadius: BorderRadius.circular(6.sp),
            //   ),
            // ),
            SizedBox(width: 10.sp),
            Container(
              width: 34.sp,
              height: 34.sp,
              decoration: BoxDecoration(
                color: const Color(0xFFECEBFF),
                borderRadius: BorderRadius.circular(12.sp),
              ),
              child: Icon(
                Icons.schedule,
                color: AppColors.primarybutton,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 10.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          activity.title,
                          style: getTextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            lineHeight: 18,
                            color: AppColors.uiBody,
                          ),
                        ),
                      ),
                      CalendarStatusPill(
                        label: activity.status,
                        backgroundColor: _statusBg,
                        textColor: _statusText,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.sp),
                  Row(
                    children: [
                      AppProfileAvatar(
                        radius: 10.sp,
                        assetPath: activity.avatarAsset,
                      ),
                      SizedBox(width: 6.sp),
                      Expanded(
                        child: Text(
                          activity.clientName,
                          style: getTextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            lineHeight: 14,
                            color: AppColors.uiMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.sp),
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          size: 12.sp, color: AppColors.uiMuted),
                      SizedBox(width: 4.sp),
                      Text(
                        activity.timeLabel,
                        style: getTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          lineHeight: 14,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
