import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/progress_trends_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/indivisual_progress/presentation/screens/progress_trend_detail_base.dart';

class NutritionOverviewScreen extends StatelessWidget {
  const NutritionOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final int? userId = _readUserId();
    final String tag = 'progress_${userId ?? 'self'}';
    final controller = Get.isRegistered<ProgressTrendsController>(tag: tag)
        ? Get.find<ProgressTrendsController>(tag: tag)
        : Get.put(ProgressTrendsController(userId: userId), tag: tag);

    return ProgressTrendDetailScaffold(
      title: "Nutrition Overview",
      subtitle: "Based on logged meals and nutrition quality",
      icon: LucideIcons.apple,
      iconBackground: const Color(0xFFEAF2FF),
      iconColor: const Color(0xFF3B82F6),
      chart: Obx(() {
        if (controller.isLoading.value) {
          return const TrendChartShimmer(height: 200);
        }
        final labels = controller.nutritionLabels.isEmpty
            ? const ["M", "T", "W", "T", "F", "S", "S"]
            : controller.nutritionLabels;
        return Column(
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
            SizedBox(
              height: 200.sp,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: 100,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 20,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.uiBorder,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30.sp,
                        interval: 20,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            "${value.toInt()}%",
                            style: getTextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              lineHeight: 12,
                              color: AppColors.uiMuted,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(top: 6.sp),
                            child: Text(
                              labels[index],
                              style: getTextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                lineHeight: 12,
                                color: AppColors.uiMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: false),
                  barGroups:
                      List.generate(controller.nutritionStacks.length, (i) {
                    final stack = controller.nutritionStacks[i];
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: stack.total,
                          rodStackItems: [
                            BarChartRodStackItem(
                              0,
                              stack.protein,
                              const Color(0xFF2EAD6B),
                            ),
                            BarChartRodStackItem(
                              stack.protein,
                              stack.protein + stack.carbs,
                              const Color(0xFF4EA1E8),
                            ),
                            BarChartRodStackItem(
                              stack.protein + stack.carbs,
                              stack.total,
                              const Color(0xFFFA983A),
                            ),
                          ],
                          width: 10.sp,
                          borderRadius: BorderRadius.circular(4.sp),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            SizedBox(height: 10.sp),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: const Color(0xFF2EAD6B), label: "Protein"),
                SizedBox(width: 12.sp),
                _LegendDot(color: const Color(0xFF4EA1E8), label: "Carbs"),
                SizedBox(width: 12.sp),
                _LegendDot(color: const Color(0xFFFA983A), label: "Fats"),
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

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.sp,
          height: 8.sp,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 4.sp),
        Text(
          label,
          style: getTextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            lineHeight: 12,
            color: AppColors.uiMuted,
          ),
        ),
      ],
    );
  }
}
