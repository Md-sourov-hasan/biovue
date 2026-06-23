import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/overview_stats_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';

class ViewActiveClients extends StatelessWidget {
  const ViewActiveClients({
    super.key,
    this.showNeedsAttention = false,
  });

  final bool showNeedsAttention;

  @override
  Widget build(BuildContext context) {
    final overviewController = Get.put(OverviewStatsController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundMint,
        elevation: 0,
        title: Text(
          "Back to Overview",
          style: getTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            lineHeight: 24,
            color: AppColors.uiTitle,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
      ),
      drawer: const GlobalAppDrawer(),
      body: Obx(
        () {
          final List<ClientModel> items =
              _filterClients(_mapOverviewClients(overviewController.clients));
          return RefreshIndicator(
            onRefresh: overviewController.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Clients",
                    style: getTextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      lineHeight: 26,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  SizedBox(height: 4.sp),
                  Text(
                    "Manage and monitor your coaching roster",
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiSubtitle,
                    ),
                  ),
                  SizedBox(height: 16.sp),
                  if (overviewController.isLoading.value &&
                      overviewController.clients.isEmpty)
                    const _ClientsLoading()
                  else if (overviewController.errorMessage.value.isNotEmpty &&
                      overviewController.clients.isEmpty)
                    Column(
                      children: [
                        Text(
                          overviewController.errorMessage.value,
                          style: getTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            lineHeight: 16,
                            color: AppColors.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.sp),
                        TextButton(
                          onPressed: overviewController.refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    )
                  else
                    _ClientsTable(
                      items: items,
                      onViewTap: (client) => TrainerClientActions.openClientDetails(client),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<ClientModel> _filterClients(List<ClientModel> clients) {
    if (showNeedsAttention) {
      return clients.where((client) => client.needsAttention).toList();
    }
    return clients.where((client) => !client.needsAttention).toList();
  }
}

List<ClientModel> _mapOverviewClients(
  List<TrainerOverviewClient> clients,
) {
  return clients
      .map(
        (client) => ClientModel.fromOverview(
          id: client.userId ?? 0,
          name: client.userName,
          goal: client.goal,
          status: client.status,
          activity: client.activity,
          projectionUsed: client.projectionUsed,
          connectionLabel: client.connectedAt,
        ),
      )
      .toList();
}

class _ClientsTable extends StatelessWidget {
  final List<ClientModel> items;
  final ValueChanged<ClientModel> onViewTap;

  const _ClientsTable({required this.items, required this.onViewTap});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.sp),
        child: Center(
          child: Text(
            "No clients available",
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              lineHeight: 18,
              color: AppColors.uiSubtitle,
            ),
          ),
        ),
      );
    }
    return Column(
      children: items.map((client) {
        return _ClientCard(
          client: client,
          onViewTap: () => onViewTap(client),
        );
      }).toList(),
    );
  }
}

class _ClientCard extends StatelessWidget {
  final ClientModel client;
  final VoidCallback onViewTap;

  const _ClientCard({required this.client, required this.onViewTap});

  Color _getStatusColor(String status) {
    final String clean = status.toLowerCase();
    if (clean.contains('attention') || clean.contains('need')) {
      return const Color(0xFFD32F2F);
    }
    if (clean.contains('inactive')) {
      return const Color(0xFF757575);
    }
    return const Color(0xFF2E7D32);
  }

  Color _getStatusBgColor(String status) {
    final String clean = status.toLowerCase();
    if (clean.contains('attention') || clean.contains('need')) {
      return const Color(0xFFFFEBEE);
    }
    if (clean.contains('inactive')) {
      return const Color(0xFFEEEEEE);
    }
    return const Color(0xFFE8F5E9);
  }

  @override
  Widget build(BuildContext context) {
    final bool canMessage = client.id > 0;
    return Container(
      margin: EdgeInsets.only(bottom: 12.sp),
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Status Circle, Name, Connected Date and Actions Menu
          Row(
            children: [
              Icon(
                Icons.circle_outlined,
                color: const Color(0xFF18A0A8),
                size: 16.sp,
              ),
              SizedBox(width: 8.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: getTextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        lineHeight: 18,
                        color: AppColors.uiTitle,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (client.connectionLabel.isNotEmpty) ...[
                      SizedBox(height: 2.sp),
                      Text(
                        client.connectionLabel,
                        style: getTextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w400,
                          lineHeight: 14,
                          color: AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  cardColor: Colors.white,
                ),
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.uiMuted,
                    size: 18.sp,
                  ),
                  padding: EdgeInsets.zero,
                  color: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  offset: Offset(0, 30.sp),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.sp),
                    side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
                  ),
                  onSelected: (value) {
                    if (value == 'view_details') {
                      onViewTap();
                    } else if (value == 'gift_projection') {
                      Get.snackbar(
                        "Gift Projection",
                        "Projection gifted to ${client.name}",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.white,
                        colorText: AppColors.uiTitle,
                      );
                    } else if (value == 'disconnect') {
                      Get.defaultDialog(
                        title: "Disconnect Client",
                        middleText: "Are you sure you want to disconnect ${client.name}?",
                        textConfirm: "Yes, Disconnect",
                        textCancel: "Cancel",
                        confirmTextColor: Colors.white,
                        buttonColor: const Color(0xFFE00018),
                        onConfirm: () {
                          Get.back();
                          Get.snackbar(
                            "Disconnected",
                            "Disconnected from ${client.name}",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.white,
                            colorText: AppColors.uiTitle,
                          );
                        },
                      );
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem<String>(
                      value: 'view_details',
                      child: Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            color: const Color(0xFF18A0A8),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            "View Details",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.uiTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'gift_projection',
                      child: Row(
                        children: [
                          Icon(
                            Icons.card_giftcard_outlined,
                            color: const Color(0xFF18A0A8),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            "Gift Projection",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.uiTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'disconnect',
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_remove_outlined,
                            color: const Color(0xFFE00018),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            "Disconnect",
                            style: getTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFE00018),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 16.sp, color: AppColors.uiBorder),
          // Row 2: Goal, Projection, Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Goal Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "GOAL",
                      style: getTextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.uiMuted,
                      ).copyWith(letterSpacing: 0.5),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      client.goal,
                      style: getTextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.uiBody,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Projection Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "PROJECTION",
                      style: getTextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.uiMuted,
                      ).copyWith(letterSpacing: 0.5),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      client.projectionUsage.value,
                      style: getTextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.uiBody,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Status Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "STATUS",
                    style: getTextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.uiMuted,
                    ).copyWith(letterSpacing: 0.5),
                  ),
                  SizedBox(height: 4.sp),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.sp, vertical: 2.sp),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(client.status),
                      borderRadius: BorderRadius.circular(8.sp),
                    ),
                    child: Text(
                      client.status,
                      style: getTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(client.status),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.sp),
          // Row 3: Last Activity Log Info & Message Icon on Bottom Right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 12.sp,
                      color: AppColors.uiMuted,
                    ),
                    SizedBox(width: 4.sp),
                    Expanded(
                      child: Text(
                        client.activity,
                        style: getTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.uiMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (canMessage)
                IconButton(
                  onPressed: () {
                    TrainerClientActions.openMessage(
                      userId: client.id,
                      name: client.name,
                    );
                  },
                  icon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: const Color(0xFF18A0A8),
                    size: 18.sp,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClientsLoading extends StatelessWidget {
  const _ClientsLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          const _ShimmerRow(height: 18),
          SizedBox(height: 12.sp),
          const _ShimmerRow(height: 42),
          SizedBox(height: 12.sp),
          const _ShimmerRow(height: 42),
          SizedBox(height: 12.sp),
          const _ShimmerRow(height: 42),
        ],
      ),
    );
  }
}

class _ShimmerRow extends StatelessWidget {
  const _ShimmerRow({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: height.sp,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(10.sp),
        ),
      ),
    );
  }
}


