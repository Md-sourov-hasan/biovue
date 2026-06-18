// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:biovue/core/utils/constants/colors.dart';

class CustomSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;
  final Color activeTrackColor;
  final Color inactiveTrackColor;
  final Color activeThumbColor;
  final Color inactiveThumbColor;
  final Color borderColor;

  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 48,
    this.height = 24,
    this.activeTrackColor = AppColors.primarybutton,
    this.inactiveTrackColor = Colors.white,
    this.activeThumbColor = Colors.white,
    this.inactiveThumbColor = AppColors.subscriptionExcludedIcon,
    this.borderColor = AppColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final double thumbSize = height - 6;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        height: height,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? activeTrackColor : inactiveTrackColor,
          borderRadius: BorderRadius.circular(height),
          border: Border.all(
              color: value
                  ? Colors.transparent
                  : Colors.grey.withValues(alpha: 0.7)),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: thumbSize,
            height: thumbSize,
            decoration: BoxDecoration(
              color: value ? activeThumbColor : inactiveThumbColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
