import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/subscription_billing_content.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/professional_subscription/controllers/professional_subscription_billing_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfessionalSubscriptionBillingScreen extends StatelessWidget {
  const ProfessionalSubscriptionBillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfessionalSubscriptionBillingController controller =
        Get.isRegistered<ProfessionalSubscriptionBillingController>()
            ? Get.find<ProfessionalSubscriptionBillingController>()
            : Get.put(ProfessionalSubscriptionBillingController());

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, void result) {
        if (!didPop) {
          controller.backToPreviousScreen();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        body: SafeArea(
          child: Obx(
            () => SubscriptionBillingContent(
              isInitialLoading: controller.isInitialLoading.value,
              loadError: controller.loadError.value,
              hasPlans: controller.visiblePlans.isNotEmpty,
              onRetry: controller.loadSubscriptionData,
              onBack: controller.backToPreviousScreen,
              topContent: InkWell(
                onTap: controller.backToPreviousScreen,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  child: Row(
                    children: <Widget>[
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
              billingCycleHeadline: controller.sectionTitle,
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
                    (ProfessionalSubscriptionPlan plan) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ProfessionalSubscriptionPlanTile(
                        plan: plan,
                        isSelected: controller.isPlanHighlighted(plan.id),
                        isCurrentPlan: controller.currentPlanId.value == plan.id,
                        selectedCycle: controller.selectedBillingCycle.value,
                        onTap: () => controller.selectPlan(plan.id),
                      ),
                    ),
                  )
                  .toList(growable: false),
              confirmButtonLabel: controller.confirmButtonLabel,
              onConfirm: controller.confirmChanges,
              confirmFillColor: controller.selectedPlan == null
                  ? const Color(0xFF95A3B8)
                  : controller.isSelectedPlanActive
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

class _ProfessionalSubscriptionPlanTile extends StatelessWidget {
  const _ProfessionalSubscriptionPlanTile({
    required this.plan,
    required this.isSelected,
    required this.isCurrentPlan,
    required this.selectedCycle,
    required this.onTap,
  });

  final ProfessionalSubscriptionPlan plan;
  final bool isSelected;
  final bool isCurrentPlan;
  final String selectedCycle;
  final VoidCallback onTap;

  _ProfessionalPlanVisuals _visualsForPlan() {
    final String normalizedName = plan.name.trim().toLowerCase();

    if (normalizedName.contains('enterprise')) {
      return const _ProfessionalPlanVisuals(
        accent: Color(0xFF0F766E),
        surface: Color(0xFFECFDF5),
        iconSurface: Color(0xFFD1FAE5),
        badgeLabel: 'Enterprise',
        icon: Icons.apartment_rounded,
      );
    }

    if (normalizedName.contains('supplement shops')) {
      return const _ProfessionalPlanVisuals(
        accent: Color(0xFF0EA5A4),
        surface: Color(0xFFEFFCF9),
        iconSurface: Color(0xFFCFF7F0),
        badgeLabel: 'Shop',
        icon: Icons.storefront_outlined,
      );
    }

    if (normalizedName.contains('professional support')) {
      return const _ProfessionalPlanVisuals(
        accent: Color(0xFF2F6BFF),
        surface: Color(0xFFF4F8FF),
        iconSurface: Color(0xFFDCE8FF),
        badgeLabel: 'Support',
        icon: Icons.health_and_safety_outlined,
      );
    }

    if (normalizedName.contains('tier 3')) {
      return const _ProfessionalPlanVisuals(
        accent: Color(0xFFF59E0B),
        surface: Color(0xFFFFF7E8),
        iconSurface: Color(0xFFFFE6B0),
        badgeLabel: 'Tier 3',
        icon: Icons.workspace_premium_rounded,
      );
    }

    if (normalizedName.contains('tier 2')) {
      return const _ProfessionalPlanVisuals(
        accent: Color(0xFF14B8A6),
        surface: Color(0xFFEFFCF9),
        iconSurface: Color(0xFFCFF7F0),
        badgeLabel: 'Tier 2',
        icon: Icons.auto_awesome_rounded,
      );
    }

    return const _ProfessionalPlanVisuals(
      accent: Color(0xFF2F6BFF),
      surface: Color(0xFFF4F8FF),
      iconSurface: Color(0xFFDCE8FF),
      badgeLabel: 'Tier 1',
      icon: Icons.groups_2_outlined,
    );
  }

  @override
  Widget build(BuildContext context) {
    final _ProfessionalPlanVisuals visuals = _visualsForPlan();
    final Color borderColor = isSelected
        ? visuals.accent
        : isCurrentPlan
            ? visuals.accent.withValues(alpha: 0.65)
            : const Color(0xFFD7E2F2);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: isSelected ? visuals.surface : Colors.white,
          borderRadius: BorderRadius.circular(18),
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
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: isSelected ? visuals.accent : visuals.iconSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    visuals.icon,
                    color: isSelected ? Colors.white : visuals.accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          _PlanBadge(
                            label: visuals.badgeLabel,
                            backgroundColor: isSelected
                                ? visuals.accent.withValues(alpha: 0.12)
                                : visuals.surface,
                            textColor: visuals.accent,
                          ),
                          if (isCurrentPlan)
                            const _PlanBadge(
                              label: 'Current',
                              backgroundColor: Color(0xFFE6FFFB),
                              textColor: Color(0xFF0F766E),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan.name,
                        style: appSemiBoldStyle(
                          fontSize: 18,
                          lineHeight: 22,
                          color: AppColors.uiTitle,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        plan.subtitle,
                        style: appRegularStyle(
                          fontSize: 13,
                          lineHeight: 18,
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
                  children: <Widget>[
                    Text(
                      plan.getDisplayPriceForCycle(selectedCycle),
                      style: appBoldStyle(
                        fontSize: 20,
                        lineHeight: 24,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    if (plan.getDisplayPeriodForCycle(selectedCycle).isNotEmpty)
                      Text(
                        plan.getDisplayPeriodForCycle(selectedCycle),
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.82)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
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
                        lineHeight: 17,
                        color: isSelected
                            ? visuals.accent
                            : const Color(0xFF6F7D8F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (plan.features.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              ...plan.features.map(
                (String item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: visuals.accent.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: visuals.accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          style: appRegularStyle(
                            fontSize: 13,
                            lineHeight: 18,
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

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: appMediumStyle(
          fontSize: 11,
          lineHeight: 12,
          color: textColor,
        ),
      ),
    );
  }
}

class _ProfessionalPlanVisuals {
  const _ProfessionalPlanVisuals({
    required this.accent,
    required this.surface,
    required this.iconSurface,
    required this.badgeLabel,
    required this.icon,
  });

  final Color accent;
  final Color surface;
  final Color iconSurface;
  final String badgeLabel;
  final IconData icon;
}
