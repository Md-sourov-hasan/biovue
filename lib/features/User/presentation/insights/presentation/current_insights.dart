import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/features/User/controllers/insights/insights_controller.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/insights/widgets/current_projection_insight_card.dart';
import 'package:biovue/features/User/presentation/insights/widgets/projection_toggle_switch.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CurrentInsightsScreen extends StatelessWidget {
  const CurrentInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<InsightsController>()
        ? Get.find<InsightsController>()
        : Get.put(InsightsController());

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
            final data = controller.insightsData.value;
            if (data == null) {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final message = controller.errorMessage.value.trim().isNotEmpty
                  ? controller.errorMessage.value
                  : 'Failed to load insights';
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
                        onPressed: controller.fetchInsights,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!data.hasItems) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No insights available right now.',
                        textAlign: TextAlign.center,
                        style: appRegularStyle(
                          fontSize: 15,
                          lineHeight: 22,
                          color: const Color(0xFF5F6A73),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: controller.fetchInsights,
                        child: const Text('Refresh'),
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
                  ProjectionToggleSwitch(
                    selectedIndex: 1,
                    onChanged: (index) {
                      controller.selectTab(index);
                      if (index == 0) {
                        Get.offNamed(AppRoute.getProjectionInsights());
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data.title,
                    style: appBoldStyle(
                      fontSize: 20,
                      lineHeight: 28,
                      color: const Color(0xFF149A94),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.subtitle,
                    style: appRegularStyle(
                      fontSize: 14,
                      lineHeight: 22,
                      color: const Color(0xFF5F6A73),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD7E3F8)),
                    ),
                    child: Text(
                      '${data.items.length} insight${data.items.length == 1 ? '' : 's'} found for your account.',
                      style: appSemiBoldStyle(
                        fontSize: 14,
                        lineHeight: 20,
                        color: const Color(0xFF2A333F),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...data.items.map(
                    (item) => CurrentProjectionInsightCard(
                      item: item,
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
