import 'package:biovue/core/common/widgets/global_appdrawer.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/Landingpage/home/controllers/subscription_controler.dart';
import 'package:biovue/features/Landingpage/home/presentation/widgets/landingpage_widgets/subscription_card.dart';
import 'package:sizer/sizer.dart';

class PricingList extends StatelessWidget {
  const PricingList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SubscriptionController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.applyRouteSelection(Get.arguments);
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundMint,
      drawer: const GlobalAppDrawer(),
      appBar: GlobalAppBar(
        onActionButtonPressed: () {
          Get.toNamed(AppRoute.homepage);
        },
        showMenuIcon: false,
        actionButtonText: "Back to Home",
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 900;
          return Obx(() {
            final plans = controller.currentPlans;
            final header = _buildPricingHeader(
              title: controller.headerTitle,
              subtitle: controller.headerSubtitle,
              audienceLabel: controller.audienceLabel,
              toggleLeftLabel: controller.toggleLeftLabel,
              toggleRightLabel: controller.toggleRightLabel,
              isRightSelected: controller.isAnnualSelected,
              showBillingToggle: controller.showBillingToggle,
              onToggle: controller.toggleBillingCycle,
            );

            if (controller.isLoadingPlans.value && plans.isEmpty) {
              return _PricingShimmer(isWide: isWide);
            }

            if (controller.plansError.value.isNotEmpty && plans.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    controller.plansError.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.subscriptionBodyText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }

            if (isWide) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      header,
                      const SizedBox(height: 24),
                      if (plans.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            controller.emptyPlansMessage,
                            style: const TextStyle(
                              color: AppColors.subscriptionBodyText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (plans.isNotEmpty)
                        Wrap(
                          spacing: 20.sp,
                          runSpacing: 20.sp,
                          children: plans
                              .map(
                                (plan) => SizedBox(
                                  width: 320.sp,
                                  child: SubscriptionCard(
                                    title: plan.title,
                                    subtitle: plan.subtitle,
                                    price: plan.price,
                                    period: plan.period,
                                    // billingNote: plan.billingNote,
                                    trialNote: plan.trialNote,
                                    description: plan.description,
                                    features: plan.features,
                                    buttonText: plan.buttonText,
                                    isLoading:
                                        controller.processingPlanId.value ==
                                            plan.planId,
                                    onButtonPressed: () {
                                      controller.subscribeToPlan(plan);
                                    },
                                    footnote: plan.footnote,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(20.sp),
              child: Column(
                children: [
                  header,
                  SizedBox(height: 20.sp),
                  for (final plan in plans) ...[
                    SubscriptionCard(
                      title: plan.title,
                      subtitle: plan.subtitle,
                      price: plan.price,
                      period: plan.period,
                      // billingNote: plan.billingNote,
                      trialNote: plan.trialNote,
                      description: plan.description,
                      features: plan.features,
                      buttonText: plan.buttonText,
                      isLoading:
                          controller.processingPlanId.value == plan.planId,
                      onButtonPressed: () {
                        controller.subscribeToPlan(plan);
                      },
                      footnote: plan.footnote,
                    ),
                    SizedBox(height: 20.sp),
                  ],
                  if (plans.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Text(
                        controller.emptyPlansMessage,
                        style: const TextStyle(
                          color: AppColors.subscriptionBodyText,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  _buildPricingFooter(),
                ],
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildPricingHeader({
    required String title,
    required String subtitle,
    required String audienceLabel,
    required String toggleLeftLabel,
    required String toggleRightLabel,
    required bool isRightSelected,
    required bool showBillingToggle,
    required VoidCallback onToggle,
  }) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.subscriptionTitle,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.subscriptionMutedText,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ),
        if (showBillingToggle) ...[
          const SizedBox(height: 16),
          const Text(
            'Billing Cycle',
            style: TextStyle(
              color: AppColors.subscriptionTitle,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Switch between monthly and annual plans.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.subscriptionMutedText,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildBillingToggle(
            leftLabel: toggleLeftLabel,
            rightLabel: toggleRightLabel,
            isRightSelected: isRightSelected,
            onToggle: onToggle,
          ),
        ],
        const SizedBox(height: 16),
        Text(
          audienceLabel,
          style: const TextStyle(
            color: Color(0xFF0FA1A6),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildBillingToggle({
    required String leftLabel,
    required String rightLabel,
    required bool isRightSelected,
    required VoidCallback onToggle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            if (isRightSelected) onToggle();
          },
          child: Text(
            leftLabel,
            style: TextStyle(
              color: isRightSelected
                  ? const Color(0xFF8A96A6)
                  : const Color(0xFF1F2D2E),
              fontSize: 14.5,
              fontWeight: isRightSelected ? FontWeight.w500 : FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isRightSelected
                  ? const Color(0xFF2F6BFF)
                  : const Color(0xFFCBD5E1),
            ),
            alignment: isRightSelected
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
          onTap: () {
            if (!isRightSelected) onToggle();
          },
          child: Text(
            rightLabel == 'Annually' ? 'Annual' : rightLabel,
            style: TextStyle(
              color: isRightSelected
                  ? const Color(0xFF1F2D2E)
                  : const Color(0xFF8A96A6),
              fontSize: 14.5,
              fontWeight: isRightSelected ? FontWeight.w700 : FontWeight.w500,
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
          child: const Text(
            'SAVE 10%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2F6BFF),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildPricingFooter() {
    return Column(
      children: [
        const Divider(
          color: AppColors.subscriptionDivider,
          height: 32,
          thickness: 1,
        ),
        const Text(
          "All professional plans include a 14-day free trial\nwith credit card required.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.subscriptionBodyText,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "*Overage rate \$1.00/ projection",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.subscriptionBodyText,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _PricingShimmer extends StatelessWidget {
  const _PricingShimmer({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const _PricingHeaderShimmer(),
              const SizedBox(height: 24),
              Wrap(
                spacing: 20.sp,
                runSpacing: 20.sp,
                children: const [
                  _PricingCardShimmer(width: 320),
                  _PricingCardShimmer(width: 320),
                  _PricingCardShimmer(width: 320),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.sp),
      child: Column(
        children: const [
          _PricingHeaderShimmer(),
          SizedBox(height: 20),
          _PricingCardShimmer(width: double.infinity),
          SizedBox(height: 20),
          _PricingCardShimmer(width: double.infinity),
          SizedBox(height: 20),
          _PricingCardShimmer(width: double.infinity),
        ],
      ),
    );
  }
}

class _PricingHeaderShimmer extends StatelessWidget {
  const _PricingHeaderShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ShimmerLine(width: 220, height: 24),
        SizedBox(height: 10),
        _ShimmerLine(width: 260, height: 12),
        SizedBox(height: 6),
        _ShimmerLine(width: 200, height: 12),
        SizedBox(height: 16),
        _ShimmerLine(width: 160, height: 18),
        SizedBox(height: 14),
        _ToggleShimmer(),
      ],
    );
  }
}

class _ToggleShimmer extends StatelessWidget {
  const _ToggleShimmer();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        _ShimmerLine(width: 60, height: 14),
        SizedBox(width: 12),
        _ShimmerPill(width: 54, height: 28),
        SizedBox(width: 12),
        _ShimmerLine(width: 70, height: 14),
      ],
    );
  }
}

class _PricingCardShimmer extends StatelessWidget {
  const _PricingCardShimmer({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width == double.infinity ? double.infinity : width.sp,
      child: Container(
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sp),
          border: Border.all(color: AppColors.subscriptionBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _ShimmerLine(width: 140, height: 18),
            SizedBox(height: 6),
            _ShimmerLine(width: 200, height: 12),
            SizedBox(height: 16),
            _ShimmerLine(width: 110, height: 26),
            SizedBox(height: 10),
            _ShimmerLine(width: 160, height: 12),
            SizedBox(height: 16),
            _ShimmerLine(width: double.infinity, height: 12),
            SizedBox(height: 8),
            _ShimmerLine(width: double.infinity, height: 12),
            SizedBox(height: 8),
            _ShimmerLine(width: 180, height: 12),
            SizedBox(height: 18),
            _ShimmerPill(width: double.infinity, height: 40),
            SizedBox(height: 10),
            _ShimmerLine(width: 120, height: 10),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        width: width == double.infinity ? double.infinity : width.sp,
        height: height.sp,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(10.sp),
        ),
      ),
    );
  }
}

class _ShimmerPill extends StatelessWidget {
  const _ShimmerPill({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        width: width == double.infinity ? double.infinity : width.sp,
        height: height.sp,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
