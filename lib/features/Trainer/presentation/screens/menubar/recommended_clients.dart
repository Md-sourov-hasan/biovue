import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/controllers/overview_stats_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/trainer_recommended_client_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/utils/trainer_client_actions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class TrainerRecommendedClientsScreen extends StatelessWidget {
  const TrainerRecommendedClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final overviewController = Get.put(OverviewStatsController());

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      appBar: const GlobalAppBar(
        showUserActions: true,
        hasNotification: true,
        notificationDestination: AppBarNotificationDestination.trainer,
      ),
      drawer: const GlobalAppDrawer(),
      body: Obx(
        () {
          final List<TrainerRecommendedClient> items =
              overviewController.resolvedRecommendedClients;

          return RefreshIndicator(
            onRefresh: overviewController.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.sp, 12.sp, 16.sp, 24.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recommended Clients',
                    style: getTextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      lineHeight: 26,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  SizedBox(height: 4.sp),
                  Text(
                    'AI-ranked clients based on fit, urgency, and follow-up needs',
                    style: getTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      lineHeight: 18,
                      color: AppColors.uiSubtitle,
                    ),
                  ),
                  SizedBox(height: 16.sp),
                  Wrap(
                    spacing: 10.sp,
                    runSpacing: 10.sp,
                    children: [
                      _StatChip(label: 'Total: ${items.length}'),
                      _StatChip(
                        label:
                            'High Priority: ${items.where((item) => item.isHighPriority).length}',
                        backgroundColor: AppColors.uiHighlightBg,
                        borderColor: AppColors.uiHighlightBorder,
                        textColor: AppColors.uiHighlightText,
                      ),
                      _StatChip(
                        label:
                            'Need Attention: ${items.where((item) => item.needsAttention).length}',
                      ),
                    ],
                  ),
                  SizedBox(height: 14.sp),
                  if (overviewController.isRecommendationsLoading.value &&
                      items.isEmpty)
                    const _RecommendedClientsLoading()
                  else if (overviewController
                          .recommendationsErrorMessage.value.isNotEmpty &&
                      items.isEmpty)
                    _RecommendedClientsError(
                      message:
                          overviewController.recommendationsErrorMessage.value,
                      onRetry: overviewController.fetchRecommendedClients,
                    )
                  else if (items.isEmpty)
                    _EmptyState(
                      message: 'No recommended clients found yet.',
                    )
                  else
                    Column(
                      children: items.map((client) {
                        final linkedClient =
                            overviewController.connectedClientModelFor(
                          client.userId,
                        );
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.sp),
                          child: _RecommendedClientCard(
                            client: client,
                            onViewTap: () {
                              if (linkedClient != null) {
                                TrainerClientActions.showClientViewModal(
                                  context,
                                  linkedClient,
                                );
                                return;
                              }

                              TrainerClientActions
                                  .showRecommendedClientViewModal(
                                context,
                                client,
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RecommendedClientCard extends StatelessWidget {
  const _RecommendedClientCard({
    required this.client,
    required this.onViewTap,
  });

  final TrainerRecommendedClient client;
  final VoidCallback onViewTap;

  @override
  Widget build(BuildContext context) {
    final bool canMessage = client.userId > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.displayName,
                      style: getTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      client.resolvedGoal,
                      style: getTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        lineHeight: 18,
                        color: AppColors.uiBody,
                      ),
                    ),
                  ],
                ),
              ),
              _PriorityPill(client: client),
            ],
          ),
          SizedBox(height: 10.sp),
          Wrap(
            spacing: 8.sp,
            runSpacing: 8.sp,
            children: [
              _InfoPill(
                text: client.resolvedStatus,
                backgroundColor: client.needsAttention
                    ? AppColors.uiHighlightBg
                    : AppColors.uiSurface,
                borderColor: client.needsAttention
                    ? AppColors.uiHighlightBorder
                    : AppColors.uiBorder,
                textColor: client.needsAttention
                    ? AppColors.uiHighlightText
                    : AppColors.uiBody,
              ),
              _InfoPill(text: client.churnLabel),
              if (client.healthConcernsLabel.isNotEmpty)
                _InfoPill(text: client.healthConcernsLabel),
            ],
          ),
          if (client.goalDescription.trim().isNotEmpty) ...[
            SizedBox(height: 10.sp),
            Text(
              client.goalDescription,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                lineHeight: 18,
                color: AppColors.uiSubtitle,
              ),
            ),
          ],
          SizedBox(height: 10.sp),
          Text(
            client.matchReason,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              lineHeight: 18,
              color: AppColors.uiBody,
            ),
          ),
          if (client.reasonForAttention.trim().isNotEmpty) ...[
            SizedBox(height: 10.sp),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.sp),
              decoration: BoxDecoration(
                color: AppColors.uiHighlightBg,
                borderRadius: BorderRadius.circular(10.sp),
                border: Border.all(color: AppColors.uiHighlightBorder),
              ),
              child: Text(
                client.reasonForAttention,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  lineHeight: 18,
                  color: AppColors.uiHighlightText,
                ),
              ),
            ),
          ],
          SizedBox(height: 12.sp),
          Row(
            children: [
              if (canMessage)
                TextButton.icon(
                  onPressed: () {
                    TrainerClientActions.openMessage(
                      userId: client.userId,
                      name: client.displayName,
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Message'),
                ),
              const Spacer(),
              TextButton.icon(
                onPressed: onViewTap,
                icon: const Icon(Icons.remove_red_eye_outlined),
                label: const Text('View'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.client});

  final TrainerRecommendedClient client;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 7.sp),
      decoration: BoxDecoration(
        color: client.isHighPriority
            ? AppColors.uiHighlightBg
            : AppColors.uiSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: client.isHighPriority
              ? AppColors.uiHighlightBorder
              : AppColors.uiBorder,
        ),
      ),
      child: Text(
        client.priorityLabel,
        style: getTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          lineHeight: 14,
          color: client.isHighPriority
              ? AppColors.uiHighlightText
              : AppColors.uiBody,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.text,
    this.backgroundColor = AppColors.uiSurface,
    this.borderColor = AppColors.uiBorder,
    this.textColor = AppColors.uiBody,
  });

  final String text;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 7.sp),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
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

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.uiBorder,
    this.textColor = AppColors.uiBody,
  });

  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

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

class _RecommendedClientsLoading extends StatelessWidget {
  const _RecommendedClientsLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(
        3,
        (_) => Padding(
          padding: EdgeInsets.only(bottom: 12.sp),
          child: AppShimmer(
            child: Container(
              width: double.infinity,
              height: 120.sp,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(14.sp),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecommendedClientsError extends StatelessWidget {
  const _RecommendedClientsError({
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
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: getTextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          lineHeight: 18,
          color: AppColors.uiSubtitle,
        ),
      ),
    );
  }
}
