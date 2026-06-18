import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/progress_trends_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/progress_trend_detail_base.dart';

class WeightProgressScreen extends StatelessWidget {
  const WeightProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final measurementController =
        MeasurementSystemController.ensureRegistered();
    final int? userId = _readUserId();
    final String tag = 'progress_${userId ?? 'self'}';
    final controller = Get.isRegistered<ProgressTrendsController>(tag: tag)
        ? Get.find<ProgressTrendsController>(tag: tag)
        : Get.put(ProgressTrendsController(userId: userId), tag: tag);

    return ProgressTrendDetailScaffold(
      title: "Weight Progress",
      subtitle: "Based on logged body weight",
      tag: "coach - aligned",
      icon: LucideIcons.scale,
      iconBackground: const Color(0xFFE6F7F6),
      iconColor: const Color(0xFF0E9F9A),
      headerBottom: Row(
        children: [
          Text(
            "Total Progress",
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(width: 6.sp),
          Obx(
            () => Text(
              controller.weightSpots.length < 2
                  ? '--'
                  : measurementController.formatMetricWeightDelta(
                      controller.weightSpots.last.y -
                          controller.weightSpots.first.y,
                    ),
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                lineHeight: 16,
                color: AppColors.primarybutton,
              ),
            ),
          ),
        ],
      ),
      chart: Obx(() {
        if (controller.isLoading.value) {
          return const TrendChartShimmer(height: 180);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                spots: controller.weightSpots,
                labels: ProgressTrendsController.fallbackWeekLabels,
                minY: 199,
                maxY: 217,
                goalY: controller.weightGoal,
                goalLabel: "Coach Goal",
                lineColor: const Color(0xFF7BD88A),
                fillColor: const Color(0xFFDDF3E2),
              ),
            ),
            SizedBox(height: 8.sp),
            Center(
              child: Text(
                'weight (${measurementController.weightUnitLabel.toLowerCase()})',
                style: getTextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  lineHeight: 12,
                  color: AppColors.uiMuted,
                ),
              ),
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
