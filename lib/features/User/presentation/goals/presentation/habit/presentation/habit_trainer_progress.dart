import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/controllers/habit_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/presentation/habit_logging.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_insight_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_period_tabs.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_progress_chart_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_section_header_card.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HabitTrainerProgressScreen extends StatelessWidget {
  const HabitTrainerProgressScreen({super.key});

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
        child: Obx(() {
          final detail = controller.currentDetail;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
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
                const SizedBox(height: 10),
                HabitProgressChartCard(
                  points: detail.progressPoints,
                  labels: detail.chartLabels,
                  title: detail.trendTitle,
                  subtitle: detail.trendSubtitle,
                  legend: detail.progressLegend,
                  maxY: detail.progressMaxY,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: _StatCard(
                            title: 'AVERAGE', value: detail.weeklyAverage)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _StatCard(
                            title: 'CONSISTENCY', value: detail.consistency)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: _StatCard(
                            title: 'BEST STREAK', value: detail.bestStreak)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        title: 'CURRENT TREND',
                        value: detail.currentTrend,
                        valueColor: const Color(0xFF17A34A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                HabitInsightCard(item: detail.insight),
                if (detail.coachNote != null) ...[
                  const SizedBox(height: 10),
                  HabitInsightCard(item: detail.coachNote!),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: CustomAppButton(
                    prefixIcon: LucideIcons.calendarCheck,
                    text: detail.progressActionText,
                    onPressed: () => Get.to(() => const HabitLoggingScreen()),
                    fillColor: const Color(0xFF1CA8AA),
                    textColor: Colors.white,
                    suffixIcon: null,
                    fontSize: 18 / 1.2,
                    radious: 10,
                    showShadow: false,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    this.valueColor = const Color(0xFF1F2C3E),
  });

  final String title;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC7D9FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: appBoldStyle(
              fontSize: 14,
              lineHeight: 17,
              color: const Color(0xFF1C5EF0),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: appBoldStyle(
              fontSize: 45 / 2,
              lineHeight: 24,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
