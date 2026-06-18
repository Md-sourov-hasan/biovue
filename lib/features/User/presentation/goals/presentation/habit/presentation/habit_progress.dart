import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/controllers/habit_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/presentation/habit_logging.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/activity_dashboard_trends_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_insight_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_period_tabs.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_progress_chart_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_section_header_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/hydration_progress_chart_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/nutrition_overview_chart_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/sleep_progress_chart_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/stress_progress_chart_card.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/features/nutritionist/presentation/screens/food_log_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HabitProgressScreen extends StatelessWidget {
  const HabitProgressScreen({super.key});

  void _openLogScreen(HabitDetailModel detail) {
    if (detail.title == 'Nutrition') {
      Get.to(() => const FoodLogScreen());
      return;
    }
    Get.to(() => const HabitLoggingScreen());
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<HabitController>()
        ? Get.find<HabitController>()
        : Get.put(HabitController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: UserSectionAppBar(
        backLabel: 'Back to Habit',
        onBack: Get.back,
      ),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.habits,
          child: Obx(() {
            final detail = controller.currentDetail;
            final groupedProgress = _groupProgressData(
              labels: detail.chartLabels,
              points: detail.progressPoints,
              mode: controller.selectedProgressTab.value,
            );
            final groupedNutrition = _groupNutritionData(
              labels: detail.chartLabels,
              protein: detail.proteinPercentages ?? const [],
              carbs: detail.carbsPercentages ?? const [],
              fats: detail.fatsPercentages ?? const [],
              mode: controller.selectedProgressTab.value,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HabitSectionHeaderCard(
                    title: detail.progressTitle,
                    subtitle: detail.progressSubtitle,
                    icon: detail.icon,
                  ),
                  const SizedBox(height: 10),
                  HabitPeriodTabs(
                    selectedIndex: controller.selectedProgressTab.value,
                    onChanged: controller.selectProgressTab,
                  ),
                  const SizedBox(height: 12),
                  detail.title == 'Nutrition'
                      ? NutritionOverviewChartCard(
                          proteinPercentages: groupedNutrition.protein,
                          carbsPercentages: groupedNutrition.carbs,
                          fatsPercentages: groupedNutrition.fats,
                          labels: groupedNutrition.labels,
                        )
                      : detail.title == 'Sleep'
                          ? SleepProgressChartCard(
                              points: groupedProgress.points,
                              labels: groupedProgress.labels,
                            )
                          : detail.title == 'Activity'
                              ? ActivityDashboardTrendsCard(
                                  points: groupedProgress.points,
                                  labels: groupedProgress.labels,
                                  maxY: detail.progressMaxY,
                                  legend: detail.progressLegend,
                                  title: detail.trendTitle,
                                  subtitle: detail.trendSubtitle,
                                )
                              : detail.title == 'Hydration'
                                  ? HydrationProgressChartCard(
                                      points: groupedProgress.points,
                                      labels: groupedProgress.labels,
                                    )
                                  : detail.title == 'Stress'
                                      ? StressProgressChartCard(
                                          points: groupedProgress.points,
                                          labels: groupedProgress.labels,
                                        )
                                      : HabitProgressChartCard(
                                          points: groupedProgress.points,
                                          labels: groupedProgress.labels,
                                          title: detail.trendTitle,
                                          subtitle: detail.trendSubtitle,
                                          legend: detail.progressLegend,
                                          maxY: detail.progressMaxY,
                                        ),
                  const SizedBox(height: 12),
                  if (detail.reportPeriod.isNotEmpty) ...[
                    _ReportPeriodChip(label: detail.reportPeriod),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          metric: HabitMetricModel(
                            title: 'Average',
                            value: detail.weeklyAverage.isEmpty
                                ? '--'
                                : detail.weeklyAverage,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          metric: HabitMetricModel(
                            title: 'Consistency',
                            value: detail.consistency.isEmpty
                                ? '--'
                                : detail.consistency,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          metric: HabitMetricModel(
                            title: 'Best Streak',
                            value: detail.bestStreak.isEmpty
                                ? '--'
                                : detail.bestStreak,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          metric: HabitMetricModel(
                            title: 'Current Trend',
                            value: detail.currentTrend.isEmpty
                                ? '--'
                                : detail.currentTrend,
                            valueColor: const Color(0xFF17A34A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  HabitInsightCard(item: detail.insight),
                  if (detail.coachNote != null) ...[
                    const SizedBox(height: 14),
                    HabitInsightCard(item: detail.coachNote!),
                  ],
                  if (detail.professionNotes.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _ProfessionNotesSection(notes: detail.professionNotes),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: CustomAppButton(
                      prefixIcon: LucideIcons.calendarCheck,
                      text: detail.progressActionText,
                      onPressed: () => _openLogScreen(detail),
                      fillColor: const Color(0xFF3A6ECF),
                      textColor: Colors.white,
                      suffixIcon: null,
                      fontSize: 15,
                      radious: 11,
                      showShadow: false,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _GroupedChartData {
  const _GroupedChartData({
    required this.labels,
    required this.points,
  });

  final List<String> labels;
  final List<double> points;
}

class _GroupedNutritionData {
  const _GroupedNutritionData({
    required this.labels,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  final List<String> labels;
  final List<double> protein;
  final List<double> carbs;
  final List<double> fats;
}

_GroupedChartData _groupProgressData({
  required List<String> labels,
  required List<double> points,
  required int mode,
}) {
  return _GroupedChartData(labels: labels, points: points);
}

_GroupedNutritionData _groupNutritionData({
  required List<String> labels,
  required List<double> protein,
  required List<double> carbs,
  required List<double> fats,
  required int mode,
}) {
  return _GroupedNutritionData(
    labels: labels,
    protein: protein,
    carbs: carbs,
    fats: fats,
  );
}

class _ReportPeriodChip extends StatelessWidget {
  const _ReportPeriodChip({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF7FF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFCFE2FF)),
        ),
        child: Text(
          label,
          style: appMediumStyle(
            fontSize: 12,
            lineHeight: 14,
            color: const Color(0xFF325A86),
          ),
        ),
      ),
    );
  }
}

class _ProfessionNotesSection extends StatelessWidget {
  const _ProfessionNotesSection({
    required this.notes,
  });

  final List<HabitProfessionNoteModel> notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E3F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Professional Notes',
            style: appBoldStyle(
              fontSize: 15.5,
              lineHeight: 20,
              color: const Color(0xFF17324D),
            ),
          ),
          const SizedBox(height: 10),
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F8FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD4E2F7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note.providerName.isNotEmpty) ...[
                      Text(
                        note.providerName,
                        style: appBoldStyle(
                          fontSize: 13,
                          lineHeight: 16,
                          color: const Color(0xFF2F67CF),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      note.note,
                      style: appRegularStyle(
                        fontSize: 14,
                        lineHeight: 20,
                        color: const Color(0xFF334155),
                      ),
                    ),
                    if (note.createdAt.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        note.createdAt,
                        style: appMediumStyle(
                          fontSize: 12,
                          lineHeight: 14,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.metric,
  });

  final HabitMetricModel metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD7E3F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.title,
            style: appBoldStyle(
              fontSize: 14,
              lineHeight: 17,
              color: const Color(0xFF2F67CF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            metric.value,
            style: appBoldStyle(
              fontSize: 17.sp,
              lineHeight: 22,
              color: metric.valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
