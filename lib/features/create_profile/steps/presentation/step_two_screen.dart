import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/create_profile/steps/controller/create_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StepTwoScreen extends StatelessWidget {
  const StepTwoScreen({super.key});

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
                    _FieldLabel(
                      icon: Icons.calendar_today_outlined,
                      label: 'Age',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    _PlainTextField(
                      controller: c.ageController,
                      hint: '30',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.male_rounded,
                      label: 'Sex',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    Obx(() => _DropdownField<String>(
                          value: c.selectedSex.value,
                          hint: 'Select.....',
                          items: c.sexOptions,
                          onChanged: c.onSexChanged,
                        )),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.tune_rounded,
                      label: 'Preferred Units',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    Obx(
                      () => _UnitSystemSelector(
                        options: c.measurementSystemOptions,
                        selectedValue: c.selectedMeasurementSystem.value,
                        onChanged: c.onMeasurementSystemChanged,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.height,
                      label: 'Height',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    Obx(() => _NumberWithUnitRow(
                          valueController: c.heightController,
                          hint: '30',
                          unitLabel: c.selectedHeightUnit,
                          showSpinner: true,
                        )),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.monitor_weight_outlined,
                      label: 'Weight',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    Obx(() => _NumberWithUnitRow(
                          valueController: c.weightController,
                          hint: '70',
                          unitLabel: c.selectedWeightUnit,
                          showSpinner: true,
                        )),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.favorite_border_rounded,
                      label: 'Body Fat(Optional %)',
                      required: false,
                    ),
                    SizedBox(height: 8.h),
                    _PlainTextField(
                      controller: c.bodyFatController,
                      hint: '30',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.location_on_outlined,
                      label: 'Location',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    _PlainTextField(
                      controller: c.locationController,
                      hint: 'Dublin',
                      keyboardType: TextInputType.text,
                    ),
                    SizedBox(height: 20.h),
                    _FieldLabel(
                      icon: Icons.location_on_outlined,
                      label: 'Zip Code',
                      required: true,
                    ),
                    SizedBox(height: 8.h),
                    _PlainTextField(
                      controller: c.zipcodeController,
                      hint: '12345',
                      keyboardType: TextInputType.text,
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
              controller.stepLabel(2),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepLabelClr,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              controller.progressLabel(2),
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
            value: controller.progressPercentForStep(2) / 100,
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
            Icons.menu_book_outlined,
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
                controller.stepTwoSectionTitle,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                controller.stepTwoSectionSubtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.subtitleGrey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool required;

  const _FieldLabel({
    required this.icon,
    required this.label,
    required this.required,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            color: AppColors.iconBg,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, size: 17.sp, color: AppColors.iconColor),
        ),
        SizedBox(width: 10.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.labelColor,
          ),
        ),
        if (required) ...[
          SizedBox(width: 3.w),
          Text(
            '*',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.requiredRed,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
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
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(fontSize: 14.sp, color: AppColors.fieldText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14.sp, color: AppColors.fieldHint),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.progressBlue, width: 1.5),
        ),
      ),
    );
  }
}

class _NumberWithUnitRow extends StatelessWidget {
  final TextEditingController valueController;
  final String hint;
  final String unitLabel;
  final bool showSpinner;

  const _NumberWithUnitRow({
    required this.valueController,
    required this.hint,
    required this.unitLabel,
    this.showSpinner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            controller: valueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
            ],
            style: TextStyle(fontSize: 14.sp, color: AppColors.fieldText),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 14.sp, color: AppColors.fieldHint),
              filled: true,
              fillColor: AppColors.white,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              suffixIcon: showSpinner
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.keyboard_arrow_up_rounded,
                            size: 18.sp, color: AppColors.stepLabelClr),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 18.sp, color: AppColors.stepLabelClr),
                      ],
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide:
                    BorderSide(color: AppColors.fieldBorder, width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide:
                    const BorderSide(color: AppColors.progressBlue, width: 1.5),
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 15.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColors.fieldBorder, width: 1.2),
            ),
            child: Text(
              unitLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.fieldText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UnitSystemSelector extends StatelessWidget {
  const _UnitSystemSelector({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<String> options;
  final String selectedValue;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options
          .map(
            (String option) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: option == options.last ? 0 : 10.w,
                ),
                child: InkWell(
                  onTap: () => onChanged(option),
                  borderRadius: BorderRadius.circular(12.r),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    decoration: BoxDecoration(
                      color: selectedValue == option
                          ? AppColors.progressBlue
                          : AppColors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: selectedValue == option
                            ? AppColors.progressBlue
                            : AppColors.fieldBorder,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      option,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: selectedValue == option
                            ? AppColors.white
                            : AppColors.fieldText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<T> items;
  final void Function(T?) onChanged;

  const _DropdownField({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.fieldBorder, width: 1.2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20.sp,
            color: AppColors.stepLabelClr,
          ),
          hint: Text(
            hint,
            style: TextStyle(fontSize: 14.sp, color: AppColors.fieldHint),
          ),
          style: TextStyle(fontSize: 14.sp, color: AppColors.fieldText),
          items: items
              .map((e) => DropdownMenuItem<T>(
                    value: e,
                    child: Text(e.toString()),
                  ))
              .toList(),
          onChanged: onChanged,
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
        onTap:
            controller.isSubmitting.value ? null : controller.onContinueStepTwo,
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
