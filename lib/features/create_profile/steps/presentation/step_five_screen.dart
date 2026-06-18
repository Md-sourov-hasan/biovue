import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/create_profile/steps/controller/create_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StepFiveScreen extends StatelessWidget {
  const StepFiveScreen({super.key});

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
                    _ConditionGrid(controller: c),
                    SizedBox(height: 12.h),
                    _MedicationField(controller: c),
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
              controller.stepLabel(5),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepLabelClr,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              controller.progressLabel(5),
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
            value: controller.progressPercentForStep(5) / 100,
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
            Icons.local_hospital_outlined,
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
                controller.stepFiveSectionTitle,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleColor,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                controller.stepFiveSectionSubtitle,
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

class _ConditionGrid extends StatelessWidget {
  final CreateProfileController controller;
  const _ConditionGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    final items = controller.conditions;
    // Pair items into rows of 2
    final List<List<int>> rows = [];
    for (int i = 0; i < items.length; i += 2) {
      rows.add([i, if (i + 1 < items.length) i + 1]);
    }

    return Obx(
      () => Column(
        children: rows.map((pair) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ConditionCard(
                    condition: items[pair[0]],
                    isSelected: controller.isConditionSelected(pair[0]),
                    onTap: () => controller.toggleCondition(pair[0]),
                  ),
                ),
                SizedBox(width: 12.w),
                if (pair.length > 1)
                  Expanded(
                    child: _ConditionCard(
                      condition: items[pair[1]],
                      isSelected: controller.isConditionSelected(pair[1]),
                      onTap: () => controller.toggleCondition(pair[1]),
                    ),
                  )
                else
                  const Expanded(child: SizedBox()),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  final MedicalCondition condition;
  final bool isSelected;
  final VoidCallback onTap;

  const _ConditionCard({
    required this.condition,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    condition.title,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardTitle,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    condition.category,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.cardCategory,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            // Animated checkbox
            _ConditionCheckbox(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _ConditionCheckbox extends StatelessWidget {
  final bool isSelected;
  const _ConditionCheckbox({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.checkboxActive : Colors.transparent,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(
          color:
              isSelected ? AppColors.checkboxActive : AppColors.checkboxBorder,
          width: 1.6,
        ),
      ),
      child: isSelected
          ? Icon(Icons.check_rounded, size: 13.sp, color: Colors.white)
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
        onTap:
            controller.isSubmitting.value ? null : controller.onSubmitStepFive,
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
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.isSubmitting.value ? 'Saving...' : 'Continue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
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

class _MedicationField extends StatelessWidget {
  const _MedicationField({required this.controller});

  final CreateProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current Medication',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.cardTitle,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: TextField(
            controller: controller.currentMedicationController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Add current medication if any',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
