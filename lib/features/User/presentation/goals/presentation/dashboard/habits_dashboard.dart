import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/dashboard_shimmer.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/controllers/habit_controller.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/presentation/habit_details.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/focus_trends_card.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_dashboard_card.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HabitsDashboardScreen extends StatelessWidget {
  const HabitsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<HabitController>()
        ? Get.find<HabitController>()
        : Get.put(HabitController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 5),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.habits,
          child: Obx(() {
            final model = controller.viewModel.value;
            final isLoading = controller.isLoadingCardData.value;

            if (isLoading) {
              return const SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(12, 12, 12, 18),
                child: DashboardShimmer(),
              );
            }

            return RefreshIndicator(
              onRefresh: () => controller.refreshCardData(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...model.habitItems.asMap().entries.map(
                          (entry) => HabitDashboardCard(
                            item: entry.value,
                            onViewDetails: () {
                              controller.selectHabit(entry.key);
                              Get.to(() => const HabitDetailsScreen());
                            },
                          ),
                        ),
                    const SizedBox(height: 10),
                    FocusTrendsCard(text: model.focusTrendText),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
