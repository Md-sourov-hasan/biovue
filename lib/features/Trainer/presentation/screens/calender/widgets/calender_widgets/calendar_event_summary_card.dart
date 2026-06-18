import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/widgets/calender_widgets/calendar_status_pill.dart';

class CalendarEventSummaryCard extends StatelessWidget {
  final String name;
  final String typeLabel;
  final String status;
  final String avatarAsset;

  const CalendarEventSummaryCard({
    super.key,
    required this.name,
    required this.typeLabel,
    required this.status,
    required this.avatarAsset,
  });

  Color get _statusBg {
    switch (status.toLowerCase()) {
      case 'missed':
        return const Color(0xFFFDE8E8);
      case 'upcoming':
        return const Color(0xFFE7F7EE);
      default:
        return const Color(0xFFEFF4F9);
    }
  }

  Color get _statusText {
    switch (status.toLowerCase()) {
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
    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          AppProfileAvatar(
            radius: 16.sp,
            assetPath: avatarAsset,
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: AppColors.uiBody,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  typeLabel,
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    lineHeight: 14,
                    color: AppColors.uiMuted,
                  ),
                ),
              ],
            ),
          ),
          CalendarStatusPill(
            label: status,
            backgroundColor: _statusBg,
            textColor: _statusText,
          ),
        ],
      ),
    );
  }
}
