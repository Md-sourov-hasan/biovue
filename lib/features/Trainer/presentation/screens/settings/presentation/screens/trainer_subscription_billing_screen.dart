import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/subscription_billing_content.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Trainer/presentation/screens/settings/controllers/trainer_subscription_billing_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrainerSubscriptionBillingScreen extends StatelessWidget {
  const TrainerSubscriptionBillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TrainerSubscriptionBillingController controller =
        Get.put(TrainerSubscriptionBillingController());

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, void result) {
        if (!didPop) {
          controller.backToSettings();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        body: SafeArea(
          child: Obx(
            () => SubscriptionBillingContent(
              isInitialLoading: controller.isInitialLoading.value,
              loadError: controller.loadError.value,
              hasPlans: controller.professionalPlans.isNotEmpty,
              onRetry: controller.loadSubscriptionData,
              onBack: controller.backToSettings,
              topContent: InkWell(
                onTap: controller.backToSettings,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppColors.subtitleGrey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        controller.backLabel,
                        style: appMediumStyle(
                          fontSize: 14,
                          lineHeight: 18,
                          color: AppColors.uiBody,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              pageTitle: controller.pageTitle,
              pageSubtitle: controller.pageSubtitle,
              currentPlanLabel: controller.currentPlanLabel,
              currentBillingLabel: controller.currentBillingLabel,
              currentPlanName: controller.currentPlanName,
              statusLabel: controller.statusLabel,
              summaryFootnote: controller.summaryFootnote,
              summarySideLabel: controller.summarySideLabel,
              hasActivePlan: controller.currentPlan.value != null,
              showBillingActions: true,
              canCancelSubscription: controller.canCancelSubscription,
              isCancellingPlan: controller.isCancellingPlan.value,
              isLoadingPaymentHistory: controller.isLoadingPaymentHistory.value,
              onCancelSubscription: controller.cancelSubscription,
              onViewHistory: controller.openPaymentHistory,
              billingCycleHeadline: controller.billingCycleHeadline,
              showBillingChooser: controller.showBillingChooser,
              billingCycles: controller.billingCycles,
              selectedBillingCycle: controller.selectedBillingCycle.value,
              onBillingCycleChanged: controller.setBillingCycle,
              displayBillingChipLabel: controller.displayBillingChipLabel,
              billingHint: controller.billingHint,
              emptyPlansTitle: controller.emptyPlansTitle,
              emptyPlansSubtitle: controller.emptyPlansSubtitle,
              planTiles: controller.visiblePlans
                  .map(
                    (TrainerSubscriptionPlan plan) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TrainerSubscriptionPlanTile(
                        plan: plan,
                        isSelected: controller.isPlanHighlighted(plan.id),
                        isCurrentPlan:
                            controller.currentPlanId.value == plan.id,
                        onTap: () => controller.selectPlan(plan.id),
                      ),
                    ),
                  )
                  .toList(growable: false),
              confirmButtonLabel: controller.confirmButtonLabel,
              onConfirm: controller.confirmChanges,
              confirmFillColor: controller.selectedPlan == null
                  ? const Color(0xFF95A3B8)
                  : controller.selectedPlan?.id ==
                          controller.currentPlanId.value
                      ? const Color(0xFF95A3B8)
                      : const Color(0xFF18A8AA),
              isProcessingSelection: controller.isProcessingSelection,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrainerSubscriptionPlanTile extends StatelessWidget {
  const _TrainerSubscriptionPlanTile({
    required this.plan,
    required this.isSelected,
    required this.isCurrentPlan,
    required this.onTap,
  });

  final TrainerSubscriptionPlan plan;
  final bool isSelected;
  final bool isCurrentPlan;
  final VoidCallback onTap;

  _TrainerPlanVisuals _visualsForPlan() {
    final String normalizedName = plan.name.trim().toLowerCase();

    if (normalizedName.contains('enterprise')) {
      return const _TrainerPlanVisuals(
        accent: Color(0xFF0F766E),
        surface: Color(0xFFECFDF5),
        iconSurface: Color(0xFFD1FAE5),
        badgeLabel: 'Enterprise',
      );
    }

    if (normalizedName.contains('tier 3')) {
      return const _TrainerPlanVisuals(
        accent: Color(0xFFF59E0B),
        surface: Color(0xFFFFF7E8),
        iconSurface: Color(0xFFFFE6B0),
        badgeLabel: 'Tier 3',
      );
    }

    if (normalizedName.contains('tier 2')) {
      return const _TrainerPlanVisuals(
        accent: Color(0xFF14B8A6),
        surface: Color(0xFFEFFCF9),
        iconSurface: Color(0xFFCFF7F0),
        badgeLabel: 'Tier 2',
      );
    }

    return const _TrainerPlanVisuals(
      accent: Color(0xFF2F6BFF),
      surface: Color(0xFFF4F8FF),
      iconSurface: Color(0xFFDCE8FF),
      badgeLabel: 'Tier 1',
    );
  }

  @override
  Widget build(BuildContext context) {
    final _TrainerPlanVisuals visuals = _visualsForPlan();
    final Color borderColor = isSelected
        ? visuals.accent
        : isCurrentPlan
            ? visuals.accent.withValues(alpha: 0.65)
            : const Color(0xFFBED2FF);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: isSelected ? visuals.surface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.4 : 1,
          ),
          boxShadow: isSelected
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x120F172A),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: isSelected ? visuals.accent : visuals.iconSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    plan.icon,
                    color: isSelected ? Colors.white : visuals.accent,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? visuals.accent.withValues(alpha: 0.12)
                                  : visuals.surface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              visuals.badgeLabel,
                              style: appMediumStyle(
                                fontSize: 11,
                                lineHeight: 12,
                                color: visuals.accent,
                              ),
                            ),
                          ),
                          if (isCurrentPlan) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6FFFB),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Current',
                                style: appMediumStyle(
                                  fontSize: 11,
                                  lineHeight: 12,
                                  color: const Color(0xFF0F766E),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan.name,
                        style: appSemiBoldStyle(
                          fontSize: 16,
                          lineHeight: 20,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        plan.subtitle,
                        style: appRegularStyle(
                          fontSize: 13,
                          lineHeight: 16,
                          color:
                              isSelected ? visuals.accent : AppColors.uiMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      plan.displayPrice,
                      style: appBoldStyle(
                        fontSize: 17,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    if (plan.displayPeriod.isNotEmpty)
                      Text(
                        plan.displayPeriod,
                        style: appRegularStyle(
                          fontSize: 12,
                          lineHeight: 14,
                          color: AppColors.uiMuted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.82)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color:
                        isSelected ? visuals.accent : const Color(0xFF6F7D8F),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      plan.trailingNote,
                      style: appRegularStyle(
                        fontSize: 12.5,
                        lineHeight: 16,
                        color: isSelected
                            ? visuals.accent
                            : const Color(0xFF6F7D8F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected && plan.previewBenefits.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...plan.previewBenefits.map(
                (String item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: visuals.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          style: appRegularStyle(
                            fontSize: 12.5,
                            lineHeight: 16,
                            color: const Color(0xFF3B4A5C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrainerPlanVisuals {
  const _TrainerPlanVisuals({
    required this.accent,
    required this.surface,
    required this.iconSurface,
    required this.badgeLabel,
  });

  final Color accent;
  final Color surface;
  final Color iconSurface;
  final String badgeLabel;
}
