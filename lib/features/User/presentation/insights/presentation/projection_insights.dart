import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/insights/insights_controller.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/insights/widgets/projection_limits_link.dart';
import 'package:biovue/features/User/presentation/insights/widgets/projection_risk_card.dart';
import 'package:biovue/features/User/presentation/insights/widgets/projection_toggle_switch.dart';
import 'package:biovue/features/User/presentation/insights/widgets/projection_usage_dialog.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProjectionInsightsScreen extends StatelessWidget {
  const ProjectionInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final InsightsController controller = Get.isRegistered<InsightsController>()
        ? Get.find<InsightsController>()
        : Get.put(InsightsController());
    if (controller.futureInsightsData.value == null &&
        !controller.isFutureLoading.value) {
      controller.fetchFutureInsights();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 3),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.insights,
          child: Obx(() {
            final data = controller.futureInsightsData.value;
            if (data == null) {
              if (controller.isFutureLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final message =
                  controller.futureErrorMessage.value.trim().isNotEmpty
                      ? controller.futureErrorMessage.value
                      : 'Failed to load future insights';
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: controller.fetchFutureInsights,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data.usage.hasData) ...[
                    ProjectionLimitsLink(
                      onTap: () =>
                          showProjectionUsageDialog(context, data.usage),
                    ),
                    const SizedBox(height: 10),
                  ],
                  ProjectionToggleSwitch(
                    selectedIndex: 0,
                    onChanged: (index) {
                      controller.selectTab(index);
                      if (index == 1) {
                        Get.offNamed(AppRoute.getCurrentInsights());
                      }
                    },
                  ),
                  if (!data.hasItems) ...[
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'No future insights available right now.',
                        textAlign: TextAlign.center,
                        style: appRegularStyle(
                          fontSize: 15,
                          lineHeight: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          side: BorderSide.none,
                          backgroundColor: AppColors.teal,
                        ),
                        onPressed: controller.fetchFutureInsights,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                      ),
                    ),
                  ] else ...[
                    if (data.title.trim().isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Center(
                        child: Text(
                          data.title,
                          textAlign: TextAlign.center,
                          style: appBoldStyle(
                            fontSize: 44 / 2,
                            lineHeight: 30,
                            color: const Color(0xFF149A94),
                          ),
                        ),
                      ),
                    ],
                    if (data.subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          data.subtitle,
                          textAlign: TextAlign.center,
                          style: appRegularStyle(
                            fontSize: 32 / 2,
                            lineHeight: 24,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    ...data.projectionRisks.map(
                      (item) => ProjectionRiskCard(item: item),
                    ),
                  ],
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
