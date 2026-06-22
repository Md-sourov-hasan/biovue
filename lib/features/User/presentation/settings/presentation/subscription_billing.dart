import 'package:biovue/core/common/widgets/subscription_billing_content.dart';
import 'package:biovue/features/User/controllers/settings/user_subscription_billing_controller.dart';
import 'package:biovue/features/User/presentation/settings/models/user_settings_models.dart';
import 'package:biovue/features/User/presentation/settings/widgets/settings_subscription_plan_tile.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserSubscriptionBillingScreen extends StatelessWidget {
  const UserSubscriptionBillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final UserSubscriptionBillingController controller =
        Get.isRegistered<UserSubscriptionBillingController>()
            ? Get.find<UserSubscriptionBillingController>()
            : Get.put(UserSubscriptionBillingController());

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, void result) {
        if (!didPop && !controller.fromSignup) {
          controller.backToSettings();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        appBar: UserSectionAppBar(
          backLabel: controller.backLabel,
          onBack: controller.backToSettings,
          showBackButton: !controller.fromSignup,
          showAvatar: !controller.fromSignup,
        ),
        body: SafeArea(
          child: Obx(
            () => SubscriptionBillingContent(
              isInitialLoading: controller.isInitialLoading.value,
              loadError: controller.loadError.value,
              hasPlans: controller.individualPlans.isNotEmpty,
              onRetry: controller.loadSubscriptionData,
              onBack: controller.backToSettings,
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
                    (UserSubscriptionPlan plan) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SettingsSubscriptionPlanTile(
                        plan: _mapPlanTile(
                          plan,
                          controller.isPlanHighlighted(plan.id),
                          controller.selectedBillingCycle.value,
                        ),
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

  SubscriptionPlan _mapPlanTile(
      UserSubscriptionPlan plan, bool isSelected, String selectedCycle) {
    return SubscriptionPlan(
      name: plan.name,
      subtitle: plan.subtitle,
      price: plan.getDisplayPriceForCycle(selectedCycle),
      period: plan.getDisplayPeriodForCycle(selectedCycle),
      trailingNote: plan.trailingNote,
      benefits: plan.previewBenefits,
      isSelected: isSelected,
    );
  }
}
