import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_switch.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgramEditSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const ProgramEditSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            lineHeight: 18,
            color: AppColors.uiTitle,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 4.sp),
          Text(
            subtitle!,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              lineHeight: 14,
              color: AppColors.uiSubtitle,
            ),
          ),
        ],
      ],
    );
  }
}

class ProgramEditIntensityOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const ProgramEditIntensityOption({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.sp),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 4.sp),
        padding: EdgeInsets.symmetric(vertical: 8.sp),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8.sp),
        ),
        child: Center(
          child: Text(
            label,
            style: getTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              lineHeight: 16,
              color: AppColors.uiTitle,
            ),
          ),
        ),
      ),
    );
  }
}

class ProgramEditChipOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const ProgramEditChipOption({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.sp),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 6.sp),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.assentmint : Colors.white,
          borderRadius: BorderRadius.circular(20.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Text(
          label,
          style: getTextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            lineHeight: 14,
            color: AppColors.uiBody,
          ),
        ),
      ),
    );
  }
}

class ProgramEditCheckboxTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ProgramEditCheckboxTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.sp),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 10.sp),
        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.sp),
          border: Border.all(color: AppColors.uiBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 16.sp,
              height: 16.sp,
              decoration: BoxDecoration(
                color: selected ? AppColors.primarybutton : Colors.transparent,
                borderRadius: BorderRadius.circular(4.sp),
                border: Border.all(color: AppColors.uiBorder),
              ),
              child: selected
                  ? Icon(Icons.check, size: 12.sp, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 10.sp),
            Expanded(
              child: Text(
                label,
                style: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  lineHeight: 16,
                  color: AppColors.uiBody,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgramEditVisibilityHeader extends StatelessWidget {
  final String title;

  const ProgramEditVisibilityHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.remove_red_eye_outlined,
            size: 16.sp, color: AppColors.primarybutton),
        SizedBox(width: 6.sp),
        Text(
          title,
          style: getTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            lineHeight: 18,
            color: AppColors.uiTitle,
          ),
        ),
      ],
    );
  }
}

class ProgramEditVisibilityRow extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const ProgramEditVisibilityRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.sp),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
          CustomSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
