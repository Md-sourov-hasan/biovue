import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/progress_trends_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/progress_trend_detail_base.dart';

class ActivityTrendsScreen extends StatelessWidget {
  const ActivityTrendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final int? userId = _readUserId();
    final String tag = 'progress_${userId ?? 'self'}';
    final controller = Get.isRegistered<ProgressTrendsController>(tag: tag)
        ? Get.find<ProgressTrendsController>(tag: tag)
        : Get.put(ProgressTrendsController(userId: userId), tag: tag);

    return ProgressTrendDetailScaffold(
      title: "Activity Trends",
      subtitle: "Daily movement from logged activity",
      tag: "coach - aligned",
      icon: LucideIcons.activitySquare,
      iconBackground: const Color(0xFFEDE7FF),
      iconColor: const Color(0xFF7C62F4),
      chart: Obx(() {
        if (controller.isLoading.value) {
          return const TrendChartShimmer(height: 180);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (controller.errorMessage.value.isNotEmpty) ...[
              Text(
                controller.errorMessage.value,
                style: getTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  lineHeight: 14,
                  color: AppColors.uiMuted,
                ),
              ),
              SizedBox(height: 6.sp),
            ],
            Text(
              "coach - aligned",
              style: getTextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                lineHeight: 14,
                color: const Color(0xFF6D5EF6),
              ),
            ),
            SizedBox(height: 6.sp),
            SizedBox(
              height: 180.sp,
              child: TrendLineChart(
                spots: controller.activitySpots,
                labels: controller.activityLabels.isEmpty
                    ? const ["M", "T", "W", "T", "F", "S", "S"]
                    : controller.activityLabels,
                minY: 0,
                maxY: controller.maxOrFallback(controller.activitySpots, 3600),
                goalY: controller.activityGoal,
                goalLabel: "Coach Goal",
                lineColor: const Color(0xFF69C285),
                fillColor: const Color(0xFFDDF3E2),
              ),
            ),
            SizedBox(height: 8.sp),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 10.sp,
                  height: 10.sp,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF3E2),
                    borderRadius: BorderRadius.circular(2.sp),
                  ),
                ),
                SizedBox(width: 6.sp),
                Text(
                  "Steps",
                  style: getTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    lineHeight: 12,
                    color: AppColors.uiMuted,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

int? _readUserId() {
  final args = Get.arguments;
  if (args is Map && args['user_id'] != null) {
    return int.tryParse(args['user_id'].toString());
  }
  if (args is int) return args;
  return null;
}
