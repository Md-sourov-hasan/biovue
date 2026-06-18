import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/viewallclients_controller.dart';
import 'package:biovue/routes/app_routes.dart';

class ProgressTrendsSection extends StatelessWidget {
  final List<ActionTileData> items;
  final int? userId;

  const ProgressTrendsSection({
    super.key,
    required this.items,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              LucideIcons.activitySquare,
              size: 16.sp,
              color: AppColors.uiTitle,
            ),
            SizedBox(width: 8.sp),
            Text(
              "Progress & Trends",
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
        ...items.map((item) => ProgressTrendTile(item: item, userId: userId)),
      ],
    );
  }
}

class ProgressTrendTile extends StatelessWidget {
  final ActionTileData item;
  final int? userId;

  const ProgressTrendTile({super.key, required this.item, this.userId});

  @override
  Widget build(BuildContext context) {
    final style = _ProgressTrendStyle.fromIconName(item.iconName);
    final route = _routeForIconName(item.iconName);

    return InkWell(
      onTap: route == null
          ? null
          : () => Get.toNamed(
                route,
                arguments: userId == null ? null : {'user_id': userId},
              ),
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
                color: style.iconBackground,
                borderRadius: BorderRadius.circular(10.sp),
              ),
              child: Icon(
                style.icon,
                size: 18.sp,
                color: style.iconColor,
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
            if (route != null) ...[
              Icon(Icons.chevron_right, size: 18.sp, color: AppColors.uiMuted),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressTrendStyle {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  const _ProgressTrendStyle({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  static _ProgressTrendStyle fromIconName(String iconName) {
    switch (iconName) {
      case "monitor_weight":
        return _ProgressTrendStyle(
          icon: LucideIcons.scale,
          iconColor: const Color(0xFF0E9F9A),
          iconBackground: const Color(0xFFE6F7F6),
        );
      case "query_stats":
        return _ProgressTrendStyle(
          icon: LucideIcons.activity,
          iconColor: const Color(0xFF8B5CF6),
          iconBackground: const Color(0xFFF3EDFF),
        );
      case "apple":
        return _ProgressTrendStyle(
          icon: LucideIcons.apple,
          iconColor: const Color(0xFF3B82F6),
          iconBackground: const Color(0xFFEAF2FF),
        );
      case "bedtime":
        return _ProgressTrendStyle(
          icon: LucideIcons.moon,
          iconColor: const Color(0xFFF59E0B),
          iconBackground: const Color(0xFFFFF4DB),
        );
      default:
        return _ProgressTrendStyle(
          icon: LucideIcons.activitySquare,
          iconColor: AppColors.primarybutton,
          iconBackground: AppColors.uiSurface,
        );
    }
  }
}

String? _routeForIconName(String iconName) {
  switch (iconName) {
    case "monitor_weight":
      return AppRoute.weightProgress;
    case "query_stats":
      return AppRoute.activityTrends;
    case "apple":
      return AppRoute.nutritionOverview;
    case "bedtime":
      return AppRoute.sleepPatterns;
    default:
      return null;
  }
}
