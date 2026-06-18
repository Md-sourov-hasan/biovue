import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsDeliveryOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SettingsDeliveryOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.sp),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18.sp,
            height: 18.sp,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFEAF0F0) : const Color(0xFFE1E7E7),
              borderRadius: BorderRadius.circular(4.sp),
            ),
            child: selected
                ? Icon(Icons.check, size: 12.sp, color: AppColors.uiActionIcon)
                : null,
          ),
          SizedBox(width: 6.sp),
          Text(
            label,
            style: getTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              lineHeight: 14,
              color: AppColors.uiBody,
            ),
          ),
        ],
      ),
    );
  }
}
