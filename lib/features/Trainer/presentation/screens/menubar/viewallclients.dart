import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: items.isEmpty
          ? Center(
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
            )
          : Column(
              children: [
                const _ClientsHeaderRow(),
                Divider(height: 12.sp),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => Divider(height: 12.sp),
                  itemBuilder: (context, index) {
                    final client = items[index];
                    return _ClientRow(
                      client: client,
                      onViewTap: () => onViewTap(client),
                    );
                  },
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

class _ClientsHeaderRow extends StatelessWidget {
  const _ClientsHeaderRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            "USER NAME",
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              lineHeight: 14,
              color: AppColors.uiMuted,
            ).copyWith(letterSpacing: 0.4),
          ),
        ),
        Text(
          "ACTIONS",
          style: getTextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            lineHeight: 14,
            color: AppColors.uiMuted,
          ).copyWith(letterSpacing: 0.4),
        ),
      ],
    );
  }
}

class _ClientRow extends StatelessWidget {
  final ClientModel client;
  final VoidCallback onViewTap;

  const _ClientRow({required this.client, required this.onViewTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onViewTap,
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    client.name,
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiRowText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (client.needsAttention) ...[
                  SizedBox(width: 8.sp),
                  _AttentionPill(text: "Need Attention"),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              if (client.id <= 0) return;
              TrainerClientActions.openMessage(
                userId: client.id,
                name: client.name,
              );
            },
            icon: Icon(Icons.chat_bubble_outline, size: 18.sp),
            color: AppColors.uiActionIcon,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          SizedBox(width: 8.sp),
          IconButton(
            onPressed: onViewTap,
            icon: Icon(Icons.remove_red_eye_outlined, size: 18.sp),
            color: AppColors.uiActionIcon,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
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

void _openClientDetails(ClientModel client) {
  TrainerClientActions.openClientDetails(client);
}

void _showClientView(BuildContext context, ClientModel client) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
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
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "View",
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      lineHeight: 20,
                      color: AppColors.uiTitle,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            _InfoRow(label: "USER NAME", value: client.name),
            _InfoRow(label: "GOAL", value: client.goal),
            _InfoRow(
              label: "STATUS",
              value: client.status,
              valueColor: client.needsAttention
                  ? AppColors.uiStatusWarning
                  : AppColors.uiMuted,
            ),
            _InfoRow(label: "ACTIVITY", value: client.activity),
            SizedBox(height: 12.sp),
            SizedBox(
              width: double.infinity,
              child: CustomAppButton(
                text: "View Individual User",
                onPressed: () {
                  Get.back();
                  _openClientDetails(client);
                },
                prefixIcon: Icons.person_outline,
                fillColor: AppColors.primarybutton,
                textColor: Colors.white,
                suffixIcon: null,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.sp),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: getTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                lineHeight: 14,
                color: AppColors.uiMuted,
              ).copyWith(letterSpacing: 0.4),
            ),
          ),
          Text(
            value,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: valueColor ?? AppColors.uiBody,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionPill extends StatelessWidget {
  final String text;

  const _AttentionPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 4.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(color: AppColors.uiHighlightBorder),
      ),
      child: Text(
        text,
        style: getTextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          lineHeight: 12,
          color: AppColors.uiHighlightText,
        ),
      ),
    );
  }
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
