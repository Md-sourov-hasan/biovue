import 'package:biovue/core/core.dart';
import 'package:biovue/features/create_profile/steps/controller/create_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StepFourScreen extends StatelessWidget {
  const StepFourScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.isRegistered<CreateProfileController>()
        ? Get.find<CreateProfileController>()
        : Get.put(CreateProfileController(), permanent: true);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 20.w).copyWith(top: 16.h),
              child: _StepHeader(controller: c),
            ),
            SizedBox(height: 24.h),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(controller: c),
                    SizedBox(height: 6.h),
                    const Divider(color: AppColors.dividerColor, height: 1),
                    SizedBox(height: 20.h),
                    _GoalCardGroup(controller: c),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w)
                  .copyWith(bottom: 24.h, top: 8.h),
              child: _ContinueButton(controller: c),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final CreateProfileController controller;
  const _StepHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              controller.stepLabel(4),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepLabelClr,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              controller.progressLabel(4),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.stepLabelClr,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: controller.progressPercentForStep(4) / 100,
            minHeight: 5.h,
            backgroundColor: AppColors.progressTrack,
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppColors.progressBlue),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final CreateProfileController controller;
  const _SectionTitle({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: AppColors.iconBg,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            Icons.sports_score_outlined,
            color: AppColors.iconColor,
            size: 22.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.stepFourSectionTitle,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleColor,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                controller.stepFourSectionSubtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.subtitleGrey,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalCardGroup extends StatelessWidget {
  final CreateProfileController controller;
  const _GoalCardGroup({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.cardGroupBg,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Obx(
        () => Column(
          children: List.generate(
            controller.goalOptions.length,
            (index) => Padding(
              padding: EdgeInsets.only(
                bottom: index < controller.goalOptions.length - 1 ? 10.h : 0,
              ),
              child: _GoalCard(
                option: controller.goalOptions[index],
                isSelected: controller.isGoalSelected(index),
                onTap: () => controller.selectGoal(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final GoalOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color:
                isSelected ? AppColors.cardBorderActive : AppColors.cardBorder,
            width: isSelected ? 1.8 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.cardBorderActive.withValues(alpha: 0.12),
                    blurRadius: 10.r,
                    offset: Offset(0, 3.h),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6.r,
                    offset: Offset(0, 2.h),
                  ),
                ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardTitle,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    option.subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.cardSubtitle,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            _GoalRadio(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _GoalRadio extends StatelessWidget {
  final bool isSelected;
  const _GoalRadio({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 22.w,
      height: 22.w,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color:
              isSelected ? AppColors.checkboxActive : AppColors.checkboxBorder,
          width: 1.6,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: const BoxDecoration(
                  color: AppColors.checkboxActive,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final CreateProfileController controller;
  const _ContinueButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onTap: controller.isSubmitting.value
            ? null
            : controller.onContinueStepFour,
        child: SizedBox(
          width: double.infinity,
          height: 56.h,
          child: Container(
            decoration: BoxDecoration(
              color: controller.isSubmitting.value
                  ? AppColors.teal.withValues(alpha: 0.7)
                  : AppColors.teal,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.isSubmitting.value ? 'Saving...' : 'Continue',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
                if (!controller.isSubmitting.value) ...[
                  SizedBox(width: 10.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20.sp,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
