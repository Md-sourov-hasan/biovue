import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgramSpinnerField extends StatelessWidget {
  final int value;
  final String hint;
  final int step;
  final int minValue;
  final int maxValue;
  final ValueChanged<int> onChanged;

  const ProgramSpinnerField({
    super.key,
    required this.value,
    required this.hint,
    required this.onChanged,
    this.step = 1,
    this.minValue = 0,
    this.maxValue = 10000,
  });

  void _selectPrevious() {
    if (value > minValue) {
      onChanged(value - step);
    } else if (value > 0) {
      onChanged(0);
    }
  }

  void _selectNext() {
    if (value < maxValue) {
      onChanged(value + step);
    }
  }

  void _handleTextChange(String text) {
    if (text.isEmpty) {
      onChanged(0);
      return;
    }
    final intValue = int.tryParse(text);
    if (intValue != null) {
      // Prevent negative values
      if (intValue < 0) {
        onChanged(0);
        return;
      }
      if (intValue >= minValue && intValue <= maxValue) {
        onChanged(intValue);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: AppColors.uiBorder),
      ),
      child: Row(
        children: [
          // Input Field
          Expanded(
            child: TextField(
              onChanged: _handleTextChange,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              controller: TextEditingController(
                text: value > 0 ? value.toString() : '',
              )..selection = TextSelection.fromPosition(
                TextPosition(offset: value > 0 ? value.toString().length : 0),
              ),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintStyle: getTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiMuted,
                ),
              ),
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                lineHeight: 16,
                color: AppColors.uiBody,
              ),
            ),
          ),
          SizedBox(width: 8.sp),
          // Arrow Buttons Column
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Up Arrow Button
              GestureDetector(
                onTap: _selectNext,
                child: Icon(
                  LucideIcons.chevronUp,
                  size: 11.sp,
                  color: value >= maxValue ? AppColors.uiMuted : AppColors.uiTitle,
                ),
              ),
              // Down Arrow Button
              GestureDetector(
                onTap: _selectPrevious,
                child: Icon(
                  LucideIcons.chevronDown,
                  size: 11.sp,
                  color: value <= minValue ? AppColors.uiMuted : AppColors.uiTitle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
