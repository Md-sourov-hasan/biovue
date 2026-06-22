import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';


class SubscriptionBillingContent extends StatelessWidget {
  const SubscriptionBillingContent({
    super.key,
    required this.isInitialLoading,
    required this.loadError,
    required this.hasPlans,
    required this.onRetry,
    required this.onBack,
    required this.pageTitle,
    required this.pageSubtitle,
    required this.currentPlanLabel,
    required this.currentBillingLabel,
    required this.currentPlanName,
    required this.statusLabel,
    required this.summaryFootnote,
    required this.summarySideLabel,
    required this.hasActivePlan,
    required this.billingCycleHeadline,
    required this.showBillingChooser,
    required this.billingCycles,
    required this.selectedBillingCycle,
    required this.onBillingCycleChanged,
    required this.displayBillingChipLabel,
    required this.billingHint,
    required this.emptyPlansTitle,
    required this.emptyPlansSubtitle,
    required this.planTiles,
    required this.confirmButtonLabel,
    required this.onConfirm,
    required this.confirmFillColor,
    required this.isProcessingSelection,
    this.topContent,
    this.showBillingActions = false,
    this.canCancelSubscription = false,
    this.isCancellingPlan = false,
    this.isLoadingPaymentHistory = false,
    this.onCancelSubscription,
    this.onViewHistory,
  });

  final bool isInitialLoading;
  final String loadError;
  final bool hasPlans;
  final VoidCallback onRetry;
  final VoidCallback onBack;
  final String pageTitle;
  final String pageSubtitle;
  final String currentPlanLabel;
  final String currentBillingLabel;
  final String currentPlanName;
  final String statusLabel;
  final String summaryFootnote;
  final String summarySideLabel;
  final bool hasActivePlan;
  final String billingCycleHeadline;
  final bool showBillingChooser;
  final List<String> billingCycles;
  final String selectedBillingCycle;
  final ValueChanged<String> onBillingCycleChanged;
  final String Function(String cycle) displayBillingChipLabel;
  final String billingHint;
  final String emptyPlansTitle;
  final String emptyPlansSubtitle;
  final List<Widget> planTiles;
  final String confirmButtonLabel;
  final VoidCallback onConfirm;
  final Color confirmFillColor;
  final bool isProcessingSelection;
  final Widget? topContent;
  final bool showBillingActions;
  final bool canCancelSubscription;
  final bool isCancellingPlan;
  final bool isLoadingPaymentHistory;
  final VoidCallback? onCancelSubscription;
  final VoidCallback? onViewHistory;

  @override
  Widget build(BuildContext context) {
    if (isInitialLoading) {
      return _SubscriptionBillingShimmer(showTopContent: topContent != null);
    }

    if (loadError.trim().isNotEmpty && !hasPlans) {
      return _SubscriptionErrorState(
        message: loadError,
        onRetry: onRetry,
        onBack: onBack,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (topContent != null) ...[
            topContent!,
            const SizedBox(height: 18),
          ],
          _SubscriptionHeroCard(
            pageTitle: pageTitle,
            pageSubtitle: pageSubtitle,
          ),
          const SizedBox(height: 18),
          _CurrentPlanCard(
            currentPlanLabel: currentPlanLabel,
            currentBillingLabel: currentBillingLabel,
            currentPlanName: currentPlanName,
            statusLabel: statusLabel,
            summaryFootnote: summaryFootnote,
            summarySideLabel: summarySideLabel,
            hasActivePlan: hasActivePlan,
          ),
          if (showBillingActions) ...[
            const SizedBox(height: 18),
            _BillingActionCard(
              canCancelSubscription: canCancelSubscription,
              isCancellingPlan: isCancellingPlan,
              isLoadingPaymentHistory: isLoadingPaymentHistory,
              onCancelSubscription: onCancelSubscription,
              onViewHistory: onViewHistory,
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  billingCycleHeadline,
                  textAlign: TextAlign.center,
                  style: appBoldStyle(
                    fontSize: 20,
                    lineHeight: 18,
                    color: AppColors.uiTitle,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  billingHint,
                  textAlign: TextAlign.center,
                  style: appRegularStyle(
                    fontSize: 14,
                    lineHeight: 18,
                    color: AppColors.uiMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (showBillingChooser) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => onBillingCycleChanged('monthly'),
                  child: Text(
                    'Monthly',
                    style: selectedBillingCycle == 'monthly'
                        ? appBoldStyle(
                            fontSize: 14.5,
                            lineHeight: 16,
                            color: AppColors.uiTitle,
                          )
                        : appMediumStyle(
                            fontSize: 14.5,
                            lineHeight: 16,
                            color: const Color(0xFF8A96A6),
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    if (selectedBillingCycle == 'monthly') {
                      onBillingCycleChanged('yearly');
                    } else {
                      onBillingCycleChanged('monthly');
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: selectedBillingCycle == 'yearly'
                          ? const Color(0xFF2F6BFF)
                          : const Color(0xFFCBD5E1),
                    ),
                    alignment: selectedBillingCycle == 'yearly'
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => onBillingCycleChanged('yearly'),
                  child: Text(
                    'Annual',
                    style: selectedBillingCycle == 'yearly'
                        ? appBoldStyle(
                            fontSize: 14.5,
                            lineHeight: 16,
                            color: AppColors.uiTitle,
                          )
                        : appMediumStyle(
                            fontSize: 14.5,
                            lineHeight: 16,
                            color: const Color(0xFF8A96A6),
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F0FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'SAVE 10%',
                    style: appBoldStyle(
                      fontSize: 10,
                      lineHeight: 12,
                      color: const Color(0xFF2F6BFF),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (loadError.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3F1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD1CA)),
              ),
              child: Text(
                loadError,
                style: appMediumStyle(
                  fontSize: 12,
                  lineHeight: 16,
                  color: const Color(0xFFB42318),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (planTiles.isEmpty)
            _EmptyPlansState(
              title: emptyPlansTitle,
              subtitle: emptyPlansSubtitle,
              onRetry: onRetry,
            )
          else
            ...planTiles,
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: CustomAppButton(
              text: confirmButtonLabel,
              onPressed: onConfirm,
              fillColor: confirmFillColor,
              textColor: Colors.white,
              suffixIcon: isProcessingSelection ? null : Icons.north_east,
              fontSize: 15,
              radious: 10,
              showShadow: false,
              isLoading: isProcessingSelection,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionHeroCard extends StatelessWidget {
  const _SubscriptionHeroCard({
    required this.pageTitle,
    required this.pageSubtitle,
  });

  final String pageTitle;
  final String pageSubtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFEFF8FF), Color(0xFFF2FBFB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7EAF9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pageTitle,
            style: appBoldStyle(
              fontSize: 22,
              lineHeight: 26,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pageSubtitle,
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: AppColors.uiMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentPlanCard extends StatelessWidget {
  const _CurrentPlanCard({
    required this.currentPlanLabel,
    required this.currentBillingLabel,
    required this.currentPlanName,
    required this.statusLabel,
    required this.summaryFootnote,
    required this.summarySideLabel,
    required this.hasActivePlan,
  });

  final String currentPlanLabel;
  final String currentBillingLabel;
  final String currentPlanName;
  final String statusLabel;
  final String summaryFootnote;
  final String summarySideLabel;
  final bool hasActivePlan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF18A8AA), Color(0xFF14959A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                currentPlanLabel,
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 16,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                currentBillingLabel,
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 16,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  currentPlanName,
                  style: appBoldStyle(
                    fontSize: 21,
                    lineHeight: 24,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: hasActivePlan
                      ? const Color(0xFF199D7A)
                      : const Color(0xFF1F6E7D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasActivePlan
                        ? const Color(0xFF5BE2BE)
                        : const Color(0xFF65C4D4),
                  ),
                ),
                child: Text(
                  statusLabel,
                  style: appRegularStyle(
                    fontSize: 12,
                    lineHeight: 14,
                    color: const Color(0xFFE9FFFA),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  summaryFootnote,
                  style: appRegularStyle(
                    fontSize: 14,
                    lineHeight: 18,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                summarySideLabel,
                textAlign: TextAlign.right,
                style: appMediumStyle(
                  fontSize: 12,
                  lineHeight: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BillingActionCard extends StatelessWidget {
  const _BillingActionCard({
    required this.canCancelSubscription,
    required this.isCancellingPlan,
    required this.isLoadingPaymentHistory,
    this.onCancelSubscription,
    this.onViewHistory,
  });

  final bool canCancelSubscription;
  final bool isCancellingPlan;
  final bool isLoadingPaymentHistory;
  final VoidCallback? onCancelSubscription;
  final VoidCallback? onViewHistory;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Billing Actions',
            style: appSemiBoldStyle(
              fontSize: 16,
              lineHeight: 20,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Cancel your current subscription or open your payment history in a separate screen.',
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: AppColors.uiMuted,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomAppButton(
                  text: 'Cancel Plan',
                  onPressed:
                      canCancelSubscription && onCancelSubscription != null
                          ? () async {
                              final bool? confirm =
                                  await _showCancelConfirmationDialog(context);
                              if (confirm == true) {
                                onCancelSubscription!();
                              }
                            }
                          : () {},
                  fillColor: canCancelSubscription
                      ? Colors.white
                      : const Color(0xFFF2F4F7),
                  textColor: canCancelSubscription
                      ? const Color(0xFFB42318)
                      : const Color(0xFF98A2B3),
                  borderColor: canCancelSubscription
                      ? const Color(0xFFF4C6CF)
                      : const Color(0xFFD0D5DD),
                  suffixIcon: null,
                  fontSize: 14,
                  radious: 10,
                  showShadow: false,
                  isLoading: isCancellingPlan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomAppButton(
                  text: 'View History',
                  onPressed: onViewHistory ?? () {},
                  fillColor: const Color(0xFF18A8AA),
                  textColor: Colors.white,
                  borderColor: Colors.transparent,
                  suffixIcon: null,
                  fontSize: 14,
                  radious: 10,
                  showShadow: false,
                  isLoading: isLoadingPaymentHistory,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<bool?> _showCancelConfirmationDialog(BuildContext context) {
    return Get.dialog<bool>(
      Dialog(
        insetPadding: EdgeInsets.all(20.sp),
        backgroundColor: AppColors.uiModalSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.sp),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24.sp,
                    height: 24.sp,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(10.sp),
                      border: Border.all(color: const Color(0xFFFFE4E6)),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 14.sp,
                      color: const Color(0xFFE11D48),
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  Expanded(
                    child: Text(
                      'Cancel Subscription?',
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        lineHeight: 22,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.sp),
              Text(
                'Are you sure you want to cancel your current subscription plan? You will lose access to premium features.',
                style: getTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  lineHeight: 18,
                  color: AppColors.uiBody,
                ),
              ),
              SizedBox(height: 18.sp),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Get.back(result: false),
                      borderRadius: BorderRadius.circular(12.sp),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.sp),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12.sp),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          'Keep Plan',
                          textAlign: TextAlign.center,
                          style: getTextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            lineHeight: 18,
                            color: const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: InkWell(
                      onTap: () => Get.back(result: true),
                      borderRadius: BorderRadius.circular(12.sp),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.sp),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE11D48),
                          borderRadius: BorderRadius.circular(12.sp),
                        ),
                        child: Text(
                          'Yes, Cancel',
                          textAlign: TextAlign.center,
                          style: getTextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            lineHeight: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}

class _EmptyPlansState extends StatelessWidget {
  const _EmptyPlansState({
    required this.title,
    required this.subtitle,
    required this.onRetry,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBE6F2)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 30,
            color: AppColors.uiMuted,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: appSemiBoldStyle(
              fontSize: 15,
              lineHeight: 20,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: AppColors.uiMuted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 150,
            child: CustomAppButton(
              text: 'Refresh',
              onPressed: onRetry,
              fillColor: const Color(0xFF18A8AA),
              textColor: Colors.white,
              suffixIcon: null,
              fontSize: 14,
              radious: 10,
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionErrorState extends StatelessWidget {
  const _SubscriptionErrorState({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_tethering_error_rounded,
              size: 38,
              color: Color(0xFFB42318),
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load subscription details',
              textAlign: TextAlign.center,
              style: appBoldStyle(
                fontSize: 18,
                lineHeight: 22,
                color: AppColors.uiTitle,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: appRegularStyle(
                fontSize: 13,
                lineHeight: 18,
                color: AppColors.uiMuted,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 190,
              child: CustomAppButton(
                text: 'Try Again',
                onPressed: onRetry,
                fillColor: const Color(0xFF18A8AA),
                textColor: Colors.white,
                suffixIcon: null,
                fontSize: 14,
                radious: 10,
                showShadow: false,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onBack,
              child: Text(
                'Back to Settings',
                style: appMediumStyle(
                  fontSize: 13,
                  lineHeight: 16,
                  color: AppColors.uiTitle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionBillingShimmer extends StatelessWidget {
  const _SubscriptionBillingShimmer({required this.showTopContent});

  final bool showTopContent;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTopContent) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _shimmerBox(height: 16, width: 16, radius: 999),
                const SizedBox(width: 10),
                _shimmerBox(height: 16, width: 116, radius: 8),
              ],
            ),
            const SizedBox(height: 18),
          ],
          _shimmerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(height: 12, width: 84, radius: 999),
                const SizedBox(height: 12),
                _shimmerBox(height: 22, width: 180, radius: 10),
                const SizedBox(height: 8),
                _shimmerBox(height: 14, width: double.infinity, radius: 8),
                const SizedBox(height: 6),
                _shimmerBox(height: 14, width: 232, radius: 8),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _shimmerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _shimmerBox(height: 12, width: 96, radius: 8),
                    const Spacer(),
                    _shimmerBox(height: 12, width: 86, radius: 8),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _shimmerBox(height: 24, width: 170, radius: 10),
                    ),
                    const SizedBox(width: 12),
                    _shimmerBox(height: 24, width: 84, radius: 999),
                  ],
                ),
                const SizedBox(height: 10),
                _shimmerBox(height: 14, width: double.infinity, radius: 8),
                const SizedBox(height: 8),
                _shimmerBox(height: 14, width: 186, radius: 8),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _shimmerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(height: 16, width: 104, radius: 8),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _shimmerBox(height: 44, width: 120, radius: 10),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _shimmerBox(height: 44, width: 120, radius: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _shimmerBox(height: 16, width: 104, radius: 8),
              const Spacer(),
              _shimmerBox(height: 32, width: 72, radius: 999),
              const SizedBox(width: 10),
              _shimmerBox(height: 32, width: 72, radius: 999),
            ],
          ),
          const SizedBox(height: 8),
          _shimmerBox(height: 12, width: 286, radius: 8),
          const SizedBox(height: 14),
          const _ShimmerPlanTile(isEmphasized: true),
          const SizedBox(height: 12),
          const _ShimmerPlanTile(),
          const SizedBox(height: 12),
          const _ShimmerPlanTile(),
          const SizedBox(height: 14),
          _shimmerBox(height: 48, width: double.infinity, radius: 10),
        ],
      ),
    );
  }

  Widget _shimmerCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EEF7)),
      ),
      child: child,
    );
  }

  Widget _shimmerBox({
    required double height,
    required double width,
    double radius = 10,
  }) {
    return AppShimmer(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _ShimmerPlanTile extends StatelessWidget {
  const _ShimmerPlanTile({this.isEmphasized = false});

  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isEmphasized ? const Color(0xFFF6FBFF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isEmphasized ? const Color(0xFFB5D9FF) : const Color(0xFFE0E7F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _shimmerCircle(size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerLine(width: 70, height: 12),
                    const SizedBox(height: 10),
                    _shimmerLine(width: 150, height: 18),
                    const SizedBox(height: 6),
                    _shimmerLine(width: 160, height: 12),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _shimmerLine(width: 48, height: 18),
                  const SizedBox(height: 6),
                  _shimmerLine(width: 34, height: 12),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _shimmerLine(width: double.infinity, height: 46),
          if (isEmphasized) ...[
            const SizedBox(height: 12),
            _shimmerLine(width: 200, height: 12),
            const SizedBox(height: 8),
            _shimmerLine(width: 180, height: 12),
          ],
        ],
      ),
    );
  }

  Widget _shimmerCircle({required double size}) {
    return AppShimmer(
      child: Container(
        height: size,
        width: size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _shimmerLine({
    required double width,
    required double height,
  }) {
    return AppShimmer(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
