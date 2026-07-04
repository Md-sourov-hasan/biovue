import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/viewallclients.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/overview_stats_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/widgets/view_active_clients.dart';
import 'package:biovue/features/Trainer/presentation/screens/calender/presentation/screens/todays_checkins.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/pending_messages.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/professional_plan_feature_gate.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/common/widgets/gift_projection_dialog.dart';
import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/presentation/widgets/landingpage_widgets/overview_widgets.dart';
import 'package:biovue/routes/app_routes.dart';

import '../calender/presentation/screens/calender_dashboard.dart';
import '../message/presentation/screens/conversation_list.dart';
import '../message/presentation/screens/send_motivation.dart';

class Overview extends StatelessWidget {
  const Overview({super.key});

  @override
  Widget build(BuildContext context) {
    final statsController = Get.put(OverviewStatsController());
    final actions = [
      OverviewActionItem(
        title: "Review progress",
        subtitle: "Check recent updates from your clients",
        cta: "GO TO CLIENTS",
        icon: Icons.person_outline,
        onTap: () => Get.to(() => const Viewallclients()),
      ),
      OverviewActionItem(
        title: "Send motivation",
        subtitle: "Send encouragement or reminders",
        cta: "GO TO MESSAGES",
        icon: Icons.notifications_none,
        onTap: () => Get.to(() => ConversationListScreen()),
      ),
      OverviewActionItem(
        title: "Review check-ins",
        subtitle: "View scheduled check-ins for today",
        cta: "GO TO CALENDER",
        icon: Icons.calendar_today_outlined,
        onTap: () => Get.to(() => CalenderDashboard()),
      ),
    ];

    List<OverviewStatItem> buildStats() => [
          OverviewStatItem(
            value: statsController.activeClientsCount.value.toString(),
            title: "Active Clients",
            subtitle: "Currently coached",
            icon: Icons.person_outline,
            onTap: () => Get.to(() => const Viewallclients()),
          ),
          OverviewStatItem(
            value: statsController.attentionClientsCount.value.toString(),
            title: "Clients Needing Attention",
            subtitle: "Clients needing attention",
            icon: Icons.error_outline,
            onTap: () =>
                Get.to(() => const ViewActiveClients(showNeedsAttention: true)),
          ),
          OverviewStatItem(
            value: statsController.pendingMessagesCount.value.toString(),
            title: "Pending Messages",
            subtitle: "Unread client messages",
            icon: Icons.chat_bubble_outline,
            onTap: () => Get.to(() => const PendingMessagesScreen()),
          ),
          OverviewStatItem(
            value: statsController.todaysCheckinsCount.value.toString(),
            title: "Todays Check-ins",
            subtitle: "Scheduled Today",
            icon: Icons.calendar_today_outlined,
            onTap: () => Get.to(() => const TodaysCheckinsScreen()),
          ),
        ];

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        // showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: ProfessionalPlanFeatureGate(
        feature: ProfessionalPlanFeature.trainerDashboard,
        child: RefreshIndicator(
          onRefresh: statsController.refresh,
          child: Obx(() {
            if (statsController.isLoading.value &&
                statsController.clients.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
                children: [
                  const OverviewSectionHeader(
                    title: "Overview",
                    subtitle: "Your coaching activity at a glance",
                  ),
                  SizedBox(height: 16.sp),
                  const _OverviewLoadingShimmer(),
                ],
              );
            }

            if (statsController.errorMessage.value.isNotEmpty &&
                statsController.clients.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
                children: [
                  const OverviewSectionHeader(
                    title: "Overview",
                    subtitle: "Your coaching activity at a glance",
                  ),
                  SizedBox(height: 24.sp),
                  Text(
                    statsController.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      lineHeight: 18,
                      color: const Color(0xFF7C8A9A),
                    ),
                  ),
                  SizedBox(height: 12.sp),
                  Center(
                    child: TextButton(
                      onPressed: statsController.refresh,
                      child: const Text('Retry'),
                    ),
                  ),
                ],
              );
            }

            final clientsList = statsController.clients.map((client) {
              final bool canMessage = (client.userId ?? 0) > 0;
              final clientModel = ClientModel.fromOverview(
                id: client.userId ?? 0,
                name: client.userName,
                goal: client.goal,
                status: client.status,
                activity: client.activity,
                projectionUsed: client.projectionUsed,
              );
              return OverviewClientItem(
                userId: canMessage ? client.userId : null,
                name: client.userName,
                goal: client.goal,
                projectionUsed: client.projectionUsed,
                status: client.status,
                activity: client.activity,
                connectedAt: client.connectedAt,
                onViewDetails: () {
                  TrainerClientActions.openClientDetails(clientModel);
                },
                onGiftProjection: () {
                  if (client.userId != null) {
                    showGiftProjectionDialog(
                      context: context,
                      userId: client.userId!,
                      clientName: client.userName,
                    );
                  } else {
                    Get.snackbar(
                      "Error",
                      "Unable to gift projection (Invalid client ID)",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.white,
                      colorText: AppColors.uiTitle,
                    );
                  }
                },
                onDisconnect: () {
                  if (client.userId == null || client.userId! <= 0) {
                    Get.snackbar(
                      "Error",
                      "Invalid client ID",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.white,
                      colorText: AppColors.uiTitle,
                    );
                    return;
                  }

                  Get.defaultDialog(
                    title: "Disconnect Client",
                    middleText:
                        "Are you sure you want to disconnect ${client.userName}?",
                    textConfirm: "Yes, Disconnect",
                    textCancel: "Cancel",
                    confirmTextColor: Colors.white,
                    buttonColor: const Color(0xFFE00018),
                    onConfirm: () async {
                      Get.back();
                      await statsController.disconnectClient(client.userId!);
                    },
                  );
                },
              );
            }).toList();

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const OverviewSectionHeader(
                    title: "Overview",
                    subtitle: "Your coaching activity at a glance",
                  ),
                  SizedBox(height: 16.sp),
                  Obx(() {
                    final stats = buildStats();
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14.sp,
                        mainAxisSpacing: 14.sp,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: stats.length,
                      itemBuilder: (context, index) {
                        return OverviewStatCard(item: stats[index]);
                      },
                    );
                  }),
                  SizedBox(height: 24.sp),
                  OverviewSectionTitleRow(
                    title: "Clients",
                    action: "View All",
                    onTap: () {
                      Get.toNamed(AppRoute.viewAllClients);
                    },
                  ),
                  SizedBox(height: 6.sp),
                  Text(
                    "Based on recent activity and progress trends",
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: const Color(0xFF7C8A9A),
                    ),
                  ),
                  SizedBox(height: 14.sp),
                  if (statsController.isLoading.value && clientsList.isEmpty)
                    const _ShimmerCard(height: 120)
                  else if (statsController.errorMessage.value.isNotEmpty &&
                      clientsList.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Text(
                            statsController.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: getTextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              lineHeight: 18,
                              color: const Color(0xFF7C8A9A),
                            ),
                          ),
                          SizedBox(height: 8.sp),
                          TextButton(
                            onPressed: statsController.refresh,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  else if (clientsList.isEmpty)
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        "No clients found.",
                        style: getTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          lineHeight: 18,
                          color: const Color(0xFF7C8A9A),
                        ),
                      ),
                    )
                  else
                    OverviewClientsTable(items: clientsList),
                  SizedBox(height: 24.sp),
                  Text(
                    "Today’s Actions",
                    style: getTextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      lineHeight: 26,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Obx(() {
                    final List<OverviewActionItem> list = statsController
                            .todayActions.isEmpty
                        ? actions
                        : statsController.todayActions.map((action) {
                            IconData icon;
                            String cta;
                            VoidCallback onTap;

                            final String link = action.link.toLowerCase();
                            if (link.contains('client')) {
                              icon = Icons.person_outline;
                              cta = "GO TO CLIENTS";
                              onTap =
                                  () => Get.to(() => const Viewallclients());
                            } else if (link.contains('message')) {
                              icon = Icons.notifications_none;
                              cta = "GO TO MESSAGES";
                              onTap =
                                  () => Get.to(() => SendMotivationScreen());
                            } else if (link.contains('calendar')) {
                              icon = Icons.calendar_today_outlined;
                              cta = "GO TO CALENDER";
                              onTap = () => Get.to(() => CalenderDashboard());
                            } else {
                              icon = Icons.star_border;
                              cta = "VIEW";
                              onTap = () {};
                            }

                            return OverviewActionItem(
                              title: action.title,
                              subtitle: action.desc,
                              cta: cta,
                              icon: icon,
                              onTap: onTap,
                            );
                          }).toList();

                    return Column(
                      children: list
                          .map((item) => OverviewActionCard(item: item))
                          .toList(),
                    );
                  }),
                  // SizedBox(height: 20.sp),
                  // OverviewRecentActivityCard(items: activities),
                  // SizedBox(height: 20.sp),
                  // const OverviewGrowBusinessCard(),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _OverviewLoadingShimmer extends StatelessWidget {
  const _OverviewLoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14.sp,
            mainAxisSpacing: 14.sp,
            childAspectRatio: 1.05,
          ),
          itemCount: 4,
          itemBuilder: (_, __) => const _ShimmerCard(height: 110),
        ),
        SizedBox(height: 22.sp),
        Text(
          "Today’s Actions",
          style: getTextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            lineHeight: 26,
            color: const Color(0xFF0F172A),
          ),
        ),
        SizedBox(height: 12.sp),
        const _ShimmerCard(height: 70),
        SizedBox(height: 10.sp),
        const _ShimmerCard(height: 70),
        SizedBox(height: 10.sp),
        const _ShimmerCard(height: 70),
        SizedBox(height: 22.sp),
        Text(
          "Clients",
          style: getTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            lineHeight: 24,
            color: AppColors.uiTitle,
          ),
        ),
        SizedBox(height: 10.sp),
        const _ShimmerCard(height: 180),
      ],
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.sp,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: const _ShimmerBlock(),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsets.all(12.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _ShimmerLine(widthFactor: 0.55, height: 12),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.9, height: 10),
            SizedBox(height: 8),
            _ShimmerLine(widthFactor: 0.7, height: 10),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth * widthFactor,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(10.sp),
          ),
        );
      },
    );
  }
}
