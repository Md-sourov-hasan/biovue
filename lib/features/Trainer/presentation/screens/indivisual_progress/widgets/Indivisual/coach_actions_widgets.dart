import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/viewallclients_controller.dart';

class CoachActionsSection extends StatelessWidget {
  final List<ActionTileData> items;

  const CoachActionsSection({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              LucideIcons.activity,
              size: 16.sp,
              color: AppColors.uiTitle,
            ),
            SizedBox(width: 8.sp),
            Text(
              "Coach Actions",
              style: getTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                lineHeight: 22,
                color: AppColors.uiTitle,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.sp),
        ...items.map((item) => CoachActionTile(item: item)),
      ],
    );
  }
}

class CoachActionTile extends StatelessWidget {
  final ActionTileData item;

  const CoachActionTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final iconData = _iconFromAction(item.iconName);

    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12.sp),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.sp),
        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.sp),
          border: Border.all(color: AppColors.uiBorder),
          boxShadow: [
            BoxShadow(
              color: AppColors.uiCardShadow,
              blurRadius: 6.sp,
              offset: Offset(0, 3.sp),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 34.sp,
              height: 34.sp,
              decoration: BoxDecoration(
                color: AppColors.primarybutton,
                borderRadius: BorderRadius.circular(10.sp),
              ),
              child: Icon(
                iconData,
                size: 18.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Text(
                item.title,
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  lineHeight: 18,
                  color: AppColors.uiTitle,
                ),
              ),
            ),
            if (item.onTap != null)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14.sp,
                color: AppColors.uiMuted,
              ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFromAction(String iconName) {
  switch (iconName) {
    case "chat_bubble_outline":
      return LucideIcons.messageSquare;
    case "edit_note":
      return LucideIcons.stickyNote;
    case "calendar_today":
      return LucideIcons.calendar;
    case "tune":
      return LucideIcons.settings2;
    default:
      return LucideIcons.activity;
  }
}
