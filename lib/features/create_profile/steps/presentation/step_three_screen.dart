import 'package:biovue/core/core.dart';
import 'package:biovue/features/create_profile/steps/controller/create_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StepThreeScreen extends StatelessWidget {
  const StepThreeScreen({super.key});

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
                    SizedBox(height: 22.h),
                    _TwoColumnRow(
                      left: _DropdownCell(
                        icon: Icons.smoking_rooms,
                        label: 'Smoking Status',
                        hint: 'Select.....',
                        value: c.selectedSmokingStatus,
                        options: c.smokingOptions,
                        onChanged: c.onSmokingChanged,
                      ),
                      right: _DropdownCell(
                        icon: Icons.local_drink,
                        label: 'Alcohol\nConsumption',
                        hint: 'Select.....',
                        value: c.selectedAlcoholConsumption,
                        options: c.alcoholOptions,
                        onChanged: c.onAlcoholChanged,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _TwoColumnRow(
                      left: _TextCell(
                        icon: Icons.directions_walk_rounded,
                        label: 'Daily Steps',
                        controller: c.dailyStepsController,
                        hint: '30',
                      ),
                      right: _TextCell(
                        icon: Icons.fitness_center_rounded,
                        label: 'Workout Per Week',
                        controller: c.workoutPerWeekController,
                        hint: '0',
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _TwoColumnRow(
                      left: _DropdownCell(
                        icon: Icons.sports_martial_arts_rounded,
                        label: 'Strength Training\nPer Week',
                        hint: 'Select.....',
                        value: c.selectedStrengthTraining,
                        options: c.strengthTrainingOptions,
                        onChanged: c.onStrengthChanged,
                      ),
                      right: _TextCell(
                        icon: Icons.bed_rounded,
                        label: 'Sleep Hours Per\nNight',
                        controller: c.sleepHoursController,
                        hint: '7.5',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d*')),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _TwoColumnRow(
                      left: _DropdownCell(
                        icon: Icons.restaurant_menu,
                        label: 'Overall Diet Quality',
                        hint: 'Select.....',
                        value: c.selectedDietQuality,
                        options: c.dietQualityOptions,
                        onChanged: c.onDietChanged,
                      ),
                      right: _DropdownCell(
                        icon: Icons.lunch_dining_rounded,
                        label: 'Fast Food\nFrequency',
                        hint: 'Select.....',
                        value: c.selectedFastFoodFrequency,
                        options: c.fastFoodOptions,
                        onChanged: c.onFastFoodChanged,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _TwoColumnRow(
                      left: _DropdownCell(
                        icon: Icons.sentiment_dissatisfied_rounded,
                        label: 'Stress Level(1-10 max)',
                        hint: 'Select.....',
                        value: c.selectedStressLevel,
                        options: c.stressLevelOptions,
                        onChanged: c.onStressChanged,
                      ),
                      right: _TextCell(
                        icon: Icons.water_drop_outlined,
                        label: 'Water Consumption\nPer Day (Ounces)',
                        controller: c.waterConsumptionController,
                        hint: '2',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                      ),
                    ),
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
              controller.stepLabel(3),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepLabelClr,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              controller.progressLabel(3),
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
            value: controller.progressPercentForStep(3) / 100,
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
          child: Icon(Icons.workspace_premium_outlined,
              color: AppColors.iconColor, size: 22.sp),
        ),
        SizedBox(width: 12.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.stepThreeSectionTitle,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.titleColor,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              controller.stepThreeSectionSubtitle,
              style: TextStyle(fontSize: 12.sp, color: AppColors.subtitleGrey),
            ),
          ],
        ),
      ],
    );
  }
}

class _TwoColumnRow extends StatelessWidget {
  final Widget left;
  final Widget right;
  const _TwoColumnRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        SizedBox(width: 12.w),
        Expanded(child: right),
      ],
    );
  }
}

class _DropdownCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final RxnString value;
  final List<String> options;
  final void Function(String?) onChanged;

  const _DropdownCell({
    required this.icon,
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CellLabel(icon: icon, label: label),
        SizedBox(height: 8.h),
        Obx(
          () => _DropdownField(
            value: value.value,
            hint: hint,
            items: options,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _TextCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _TextCell({
    required this.icon,
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.number,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CellLabel(icon: icon, label: label),
        SizedBox(height: 8.h),
        _PlainTextField(
          controller: controller,
          hint: hint,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
        ),
      ],
    );
  }
}

class _CellLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CellLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(
            color: AppColors.iconBg,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, size: 15.sp, color: AppColors.iconColor),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.labelColor,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String? value;
  final String hint;
  final List<String> items;
  final void Function(String?) onChanged;

  const _DropdownField({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.fieldBorder, width: 1.2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              size: 18.sp, color: AppColors.stepLabelClr),
          hint: Text(hint,
              style: TextStyle(fontSize: 12.sp, color: AppColors.fieldHint)),
          style: TextStyle(fontSize: 12.sp, color: AppColors.fieldText),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _PlainTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _PlainTextField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.number,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters:
          inputFormatters ?? [FilteringTextInputFormatter.digitsOnly],
      style: TextStyle(fontSize: 13.sp, color: AppColors.fieldText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.fieldHint),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide:
              const BorderSide(color: AppColors.progressBlue, width: 1.5),
        ),
      ),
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
            : controller.onContinueStepThree,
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
