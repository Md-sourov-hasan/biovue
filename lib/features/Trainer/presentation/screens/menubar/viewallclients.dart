import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/viewallclients_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/overview_stats_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';

class Viewallclients extends StatelessWidget {
  const Viewallclients({super.key});

  @override
  Widget build(BuildContext context) {
    // Use the overview endpoint for client data instead of the view-all endpoint.
    final controller = Get.put(ViewAllClientsController(enableFetch: false));
    final overviewController = Get.put(OverviewStatsController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        // showMenuIcon: true,
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: Obx(
        () {
          final mappedClients = _mapOverviewClients(overviewController.clients);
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
                  _StatsRow(clients: mappedClients),
                  SizedBox(height: 12.sp),
                  _SearchRow(
                    controller: controller,
                    onStatusTap: () => _showStatusPopup(context, controller),
                    onSortTap: () => _showSortPopup(context, controller),
                  ),
                  SizedBox(height: 14.sp),
                  if (overviewController.isLoading.value &&
                      overviewController.clients.isEmpty)
                    const _ClientsLoading()
                  else if (overviewController.errorMessage.value.isNotEmpty &&
                      overviewController.clients.isEmpty)
                    _ClientsError(
                      message: overviewController.errorMessage.value,
                      onRetry: overviewController.refresh,
                    )
                  else
                    _ClientsTable(
                      items: _filterOverviewClients(
                        mappedClients,
                        controller,
                      ),
                      onViewTap: (client) => TrainerClientActions.openClientDetails(client),
                    ),
                  // SizedBox(height: 20.sp),
                  // SizedBox(
                  //   width: double.infinity,
                  //   child: CustomAppButton(
                  //     text: "Invite Client",
                  //     onPressed: () => InviteClientDialogs.show(context),
                  //     prefixIcon: Icons.person_add_alt_1_outlined,
                  //     fillColor: AppColors.primarybutton,
                  //     textColor: Colors.white,
                  //     suffixIcon: null,
                  //     fontSize: 16,
                  //   ),
                  // ),
                  // SizedBox(height: 12.sp),
                  // SizedBox(
                  //   width: double.infinity,
                  //   child: CustomAppButton(
                  //     text: "Back",
                  //     onPressed: () {
                  //       Get.back();
                  //     },
                  //     fillColor: Colors.white,
                  //     textColor: AppColors.uiBody,
                  //     borderColor: AppColors.uiBorder,
                  //     suffixIcon: null,
                  //     fontSize: 16,
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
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

List<ClientModel> _filterOverviewClients(
  List<ClientModel> clients,
  ViewAllClientsController controller,
) {
  final String query = controller.searchQuery.value.toLowerCase();
  final String selectedStatus = controller.statusFilter.value.toLowerCase();

  final List<ClientModel> filtered = clients.where((ClientModel client) {
    final bool matchesQuery =
        query.isEmpty || client.name.toLowerCase().contains(query);

    final bool matchesStatus = selectedStatus == 'all clients' ||
        client.status.toLowerCase() == selectedStatus;

    return matchesQuery && matchesStatus;
  }).toList();

  filtered.sort((ClientModel a, ClientModel b) {
    switch (controller.sortOption.value) {
      case 'Least Recent Activity':
        return b.activity.compareTo(a.activity);
      case 'Name (A→Z)':
        return a.name.compareTo(b.name);
      case 'Name (Z→A)':
        return b.name.compareTo(a.name);
      case 'Most Recent Activity':
      default:
        return a.activity.compareTo(b.activity);
    }
  });

  return filtered;
}

class _StatsRow extends StatelessWidget {
  final List<ClientModel> clients;

  const _StatsRow({required this.clients});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.sp,
      runSpacing: 10.sp,
      children: [
        _StatChip(label: "Total Clients: ${clients.length}"),
        _StatChip(
          label:
              "Needs Attention: ${clients.where((c) => c.needsAttention).length}",
          backgroundColor: AppColors.uiHighlightBg,
          borderColor: AppColors.uiHighlightBorder,
          textColor: AppColors.uiHighlightText,
        ),
        _StatChip(
          label:
              "On Track: ${clients.where((c) => c.status == "On Track").length}",
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  const _StatChip({
    required this.label,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.uiBorder,
    this.textColor = AppColors.uiBody,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          lineHeight: 14,
          color: textColor,
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  final ViewAllClientsController controller;
  final VoidCallback onStatusTap;
  final VoidCallback onSortTap;

  const _SearchRow({
    required this.controller,
    required this.onStatusTap,
    required this.onSortTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.sp),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.sp),
              border: Border.all(color: AppColors.uiBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 18.sp, color: AppColors.uiBulletMuted),
                SizedBox(width: 8.sp),
                Expanded(
                  child: TextField(
                    controller: controller.searchController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: "Search Clients...",
                    ),
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiBody,
                    ),
                    onChanged: controller.updateSearch,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.sp),
        _SmallOutlineButton(
          icon: Icons.filter_alt_outlined,
          label: "Status",
          onTap: onStatusTap,
        ),
        SizedBox(width: 8.sp),
        _SmallOutlineButton(
          icon: Icons.swap_vert,
          label: "Sort",
          onTap: onSortTap,
        ),
      ],
    );
  }
}

class _SmallOutlineButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SmallOutlineButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.sp),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 8.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16.sp, color: AppColors.uiMuted),
            SizedBox(width: 6.sp),
            Text(
              label,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                lineHeight: 14,
                color: AppColors.uiBody,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientsTable extends StatelessWidget {
  final List<ClientModel> items;
  final ValueChanged<ClientModel> onViewTap;

  const _ClientsTable({required this.items, required this.onViewTap});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18.sp),
          child: Text(
            "No clients found",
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

class _ClientsError extends StatelessWidget {
  const _ClientsError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: getTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              lineHeight: 18,
              color: AppColors.uiBody,
            ),
          ),
          SizedBox(height: 10.sp),
          TextButton(
            onPressed: onRetry,
            child: const Text("Retry"),
          ),
        ],
      ),
    );
  }
}

void _showSortPopup(
  BuildContext context,
  ViewAllClientsController controller,
) {
  _showOptionPopup(
    context,
    title: "Most Recent Activity",
    options: const [
      "Most Recent Activity",
      "Least Recent Activity",
      "Name (A→Z)",
      "Name (Z→A)",
    ],
    selected: controller.sortOption.value,
    onSelect: controller.updateSort,
  );
}

void _showStatusPopup(
  BuildContext context,
  ViewAllClientsController controller,
) {
  _showOptionPopup(
    context,
    title: "Status modal",
    options: const [
      "All Clients",
      "Need Attention",
      "On Track",
      "Inactive",
    ],
    selected: controller.statusFilter.value,
    onSelect: controller.updateStatus,
  );
}



void _showOptionPopup(
  BuildContext context, {
  required String title,
  required List<String> options,
  required String selected,
  required ValueChanged<String> onSelect,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        margin: EdgeInsets.all(16.sp),
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: AppColors.uiModalSurface,
          borderRadius: BorderRadius.circular(16.sp),
          boxShadow: [
            BoxShadow(
              color: AppColors.uiModalShadow,
              blurRadius: 12.sp,
              offset: Offset(0, 8.sp),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: getTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                lineHeight: 20,
                color: AppColors.uiTitle,
              ),
            ),
            SizedBox(height: 12.sp),
            ...options.map(
              (option) => InkWell(
                onTap: () {
                  onSelect(option);
                  Navigator.of(context).pop();
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.sp),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option,
                          style: getTextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            lineHeight: 18,
                            color: AppColors.uiBody,
                          ),
                        ),
                      ),
                      if (option == selected)
                        Icon(
                          Icons.check,
                          color: AppColors.primarybutton,
                          size: 18.sp,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
