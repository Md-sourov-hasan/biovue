import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/controllers/dashboard/user_dashboard_controller.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/ai_projection_card.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/focus_card.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/health_overview_card.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/log_data_button.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/mini_stat_card.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/premium_offer_carousel.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/upgrade_card.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_charts.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_sections.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_trend_card.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/dashboard_shimmer.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/wellness_score_card.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UserDashboardController>()
        ? Get.find<UserDashboardController>()
        : Get.put(UserDashboardController());
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
        onNotificationPressed: () =>
            Get.toNamed(AppRoute.getUserNotification()),
      ),
      drawer: const UserMenuBar(selectedIndex: 0),
      body: UserPlanFeatureGate(
        feature: UserPlanFeature.dashboard,
        child: RefreshIndicator(
          color: const Color(0xFF15A7A5),
          onRefresh: controller.refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
            child: Obx(() {
              final data = controller.dashboardData.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PremiumOfferCarousel(),
                  const SizedBox(height: 12),
                  DashboardWelcomeHeader(
                    title: data.welcomeTitle,
                    subtitle: data.welcomeSubtitle,
                  ),
                  const SizedBox(height: 14),
                  if (controller.overviewData.value?.data.settings.showAi ??
                      true)
                    AiProjectionCard(
                      onTapGenerate: () async {
                        final bool allowed = await planAccess.ensureAccess(
                          UserPlanFeature.projection,
                        );
                        if (!allowed) {
                          return;
                        }
                        Get.toNamed(AppRoute.getBeforeProjection());
                      },
                    ),
                  if (controller.overviewData.value?.data.settings.showAi ??
                      true)
                    const SizedBox(height: 12),
                  if (controller.overviewData.value != null) ...[
                    WellnessScoreCard(
                      score: controller
                          .overviewData.value!.data.summary.wellnessScore
                          .toDouble(),
                      maxScore: controller.overviewData.value!.data.summary
                                  .wellnessMax >
                              0
                          ? controller
                              .overviewData.value!.data.summary.wellnessMax
                              .toDouble()
                          : 100,
                      trend: controller
                              .overviewData.value!.data.summary.wellnessTrend
                              .trim()
                              .isNotEmpty
                          ? controller
                              .overviewData.value!.data.summary.wellnessTrend
                          : (controller.overviewData.value!.data.summary
                                  .wellnessFooter
                                  .trim()
                                  .isNotEmpty
                              ? controller.overviewData.value!.data.summary
                                  .wellnessFooter
                              : 'Dashboard summary'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        MiniStatCard(
                          item: DashboardMiniStat(
                            title: 'DAYS ACTIVE',
                            value:
                                '${controller.overviewData.value!.data.summary.daysActiveCurrent}/${controller.overviewData.value!.data.summary.daysActiveTotal}',
                            subtitle: controller.overviewData.value!.data
                                    .summary.daysActiveStatus
                                    .trim()
                                    .isNotEmpty
                                ? controller.overviewData.value!.data.summary
                                    .daysActiveStatus
                                : 'This week',
                            icon: Iconsax.calendar_1,
                            valueColor: const Color(0xFF2A3342),
                          ),
                        ),
                        const SizedBox(width: 10),
                        MiniStatCard(
                          item: DashboardMiniStat(
                            title: 'DATA LOGGED',
                            value: controller.overviewData.value!.data.summary
                                .dataLoggedEntries
                                .toString(),
                            subtitle: controller.overviewData.value!.data
                                    .summary.dataLoggedLabel
                                    .trim()
                                    .isNotEmpty
                                ? controller.overviewData.value!.data.summary
                                    .dataLoggedLabel
                                : 'Entries logged',
                            icon: Iconsax.calendar_1,
                            valueColor: const Color(0xFF2A3342),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (controller
                            .overviewData.value!.data.settings.showGraphs &&
                        controller.chartData.value != null) ...[
                      Row(
                        children: [
                          const Expanded(
                            child: DashboardSectionTitle(
                                title: 'Current Health Overview'),
                          ),
                          LogDataButton(
                            onPressed: () =>
                                Get.toNamed(AppRoute.getHabitsdashboard()),
                          ),
                        ],
                      ),
                    ] else
                      const DashboardSectionTitle(
                          title: 'Current Health Overview'),
                    const SizedBox(height: 10),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'Current Weight',
                        value: controller.overviewData.value!.data
                            .healthOverview.weight.current,
                        status: controller.overviewData.value!.data
                            .healthOverview.weight.status,
                        plan: controller.overviewData.value!.data.healthOverview
                            .weight.coachTarget,
                        note: '',
                        valueColor: const Color(0xFF22B455),
                      ),
                    ),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'BMI',
                        value: controller
                            .overviewData.value!.data.healthOverview.bmi.current
                            .toString(),
                        status: controller
                            .overviewData.value!.data.healthOverview.bmi.status,
                        plan: controller.overviewData.value!.data.healthOverview
                            .bmi.idealRange,
                        note: '',
                        valueColor: const Color(0xFFC8A93C),
                      ),
                    ),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'Nutrition Quality',
                        value: controller.overviewData.value!.data
                            .healthOverview.nutrition.lastMealBalance,
                        status: controller.overviewData.value!.data
                                .healthOverview.nutrition.status
                                .trim()
                                .isNotEmpty
                            ? controller.overviewData.value!.data.healthOverview
                                .nutrition.status
                            : 'Protein servings: ${controller.overviewData.value!.data.healthOverview.nutrition.proteinServings}',
                        plan: controller.overviewData.value!.data.healthOverview
                                .nutrition.avgCalories
                                .trim()
                                .isNotEmpty
                            ? controller.overviewData.value!.data.healthOverview
                                .nutrition.avgCalories
                            : controller.overviewData.value!.data.healthOverview
                                .nutrition.note,
                        note: controller.overviewData.value!.data.healthOverview
                                .nutrition.lastMeal
                                .trim()
                                .isNotEmpty
                            ? controller.overviewData.value!.data.healthOverview
                                .nutrition.lastMeal
                            : '',
                        valueColor: const Color(0xFF22B455),
                      ),
                    ),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'Daily Steps',
                        value: controller.overviewData.value!.data
                            .healthOverview.dailySteps.current,
                        status: 'Daily average',
                        plan: controller.overviewData.value!.data.healthOverview
                            .dailySteps.coachPlan,
                        note: '',
                        valueColor: const Color(0xFFCB2D2D),
                      ),
                    ),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'Sleep Hours',
                        value: controller.overviewData.value!.data
                            .healthOverview.sleepHours.current,
                        status: 'Daily average',
                        plan: controller.overviewData.value!.data.healthOverview
                            .sleepHours.coachPlan,
                        note: '',
                        valueColor: const Color(0xFFCB2D2D),
                      ),
                    ),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'Hydration',
                        value: controller.overviewData.value!.data
                            .healthOverview.hydration.currentGlasses
                            .toString(),
                        status: 'Glasses today',
                        plan: controller.overviewData.value!.data.healthOverview
                            .hydration.target,
                        note: '',
                        valueColor: const Color(0xFF2468F5),
                      ),
                    ),
                    HealthOverviewCard(
                      item: DashboardHealthItem(
                        title: 'Stress & Mood',
                        value: controller.overviewData.value!.data
                            .healthOverview.stressAndMood.avgStressLevel
                            .toString(),
                        status: controller.overviewData.value!.data
                            .healthOverview.stressAndMood.latestMood,
                        plan: 'Average stress level',
                        note: '',
                        valueColor: const Color(0xFFCB2D2D),
                      ),
                    ),
                    if (controller.fitbitHealthItems.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10, top: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F8F7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFC8ECEA)),
                        ),
                        child: Text(
                          'Fitbit update: We’ve pulled in your latest data from Fitbit.',
                          style: appMediumStyle(
                            fontSize: 13,
                            lineHeight: 18,
                            color: const Color(0xFF127C7B),
                          ),
                        ),
                      ),
                      ...controller.fitbitHealthItems
                          .map((item) => HealthOverviewCard(item: item)),
                    ],
                    if (controller
                            .overviewData.value!.data.settings.showGraphs &&
                        controller.chartData.value != null) ...[
                      const SizedBox(height: 8),
                      const DashboardSectionTitle(
                          title: 'Your Progress & Trends'),
                      const SizedBox(height: 10),
                      TrendTabs(
                        selectedIndex: controller.selectedTrendTab.value,
                        onChanged: controller.updateSelectedTrendTab,
                      ),
                      const SizedBox(height: 12),
                      const SizedBox(height: 12),
                      TrendCardContainer(
                        title: 'Weight Progress',
                        subtitle: 'Based on logged body weight',
                        icon: Icons.monitor_weight_outlined,
                        trailing: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              controller
                                  .dashboardData.value.weightProgressLabel,
                              style: appRegularStyle(
                                fontSize: 12,
                                lineHeight: 14,
                                color: const Color(0xFF8A95A9),
                              ),
                            ),
                            Text(
                              controller
                                  .dashboardData.value.weightProgressValue,
                              style: appBoldStyle(
                                fontSize: 15,
                                lineHeight: 16,
                                color: const Color(0xFF189D8A),
                              ),
                            ),
                          ],
                        ),
                        child: Obx(() => controller.isChartLoading.value
                            ? DashboardShimmer.chartShimmer()
                            : WeightProgressChart(
                                charts: controller.chartData.value!.charts)),
                      ),
                      TrendCardContainer(
                        title: 'Activity Trends',
                        subtitle: 'Daily movement from logged activity',
                        icon: Icons.directions_walk,
                        child: Obx(() => controller.isChartLoading.value
                            ? DashboardShimmer.chartShimmer()
                            : ActivityChart(
                                charts: controller.chartData.value!.charts)),
                      ),
                      TrendCardContainer(
                        title: 'Nutrition Overview',
                        subtitle: 'Based on logged meals and nutrition quality',
                        icon: Iconsax.cup,
                        child: Obx(() => controller.isChartLoading.value
                            ? DashboardShimmer.chartShimmer()
                            : NutritionChart(
                                charts: controller.chartData.value!.charts)),
                      ),
                      TrendCardContainer(
                        title: 'Sleep patterns',
                        subtitle:
                            'Based on logged sleep duration and consistency',
                        icon: Icons.bed_outlined,
                        child: Obx(() => controller.isChartLoading.value
                            ? DashboardShimmer.chartShimmer()
                            : SleepPatternChart(
                                charts: controller.chartData.value!.charts)),
                      ),
                    ],
                  ] else if (controller.isLoading.value) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: DashboardShimmer(),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              'Unable to load dashboard data.\nPlease try again later.',
                              textAlign: TextAlign.center,
                              style: appRegularStyle(
                                fontSize: 14,
                                lineHeight: 20,
                                color: const Color(0xFF8A95A9),
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => controller.fetchDashboardData(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF189D8A),
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  DashboardSectionTitle(
                    title: "Today's Focus",
                    actionText: 'View All Insights  >',
                    onActionTap: () {
                      Get.toNamed(AppRoute.getCurrentInsights());
                    },
                  ),
                  const SizedBox(height: 8),
                  ...dashboardFocusItems.map((item) => FocusCard(item: item)),
                  const SizedBox(height: 4),
                  UpgradeCard(onTap: () {
                    Get.toNamed(AppRoute.getuserSubscriptionBilling());
                  }),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
