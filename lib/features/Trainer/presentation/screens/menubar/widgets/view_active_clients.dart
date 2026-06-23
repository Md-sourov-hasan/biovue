import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/overview_stats_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';
import 'package:biovue/routes/app_routes.dart';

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
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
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
          IconButton(
            onPressed: () {},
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
                  client.needsAttention
                  ? Get.toNamed(
                      AppRoute.needAttentionClient,
                      arguments: client,
                    )                  :
                  Get.toNamed(
                    AppRoute.indivualClient,
                    arguments: client,
                  );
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
