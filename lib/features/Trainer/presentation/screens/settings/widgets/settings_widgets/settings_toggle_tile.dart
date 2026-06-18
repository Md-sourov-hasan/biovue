import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_switch.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsToggleTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsToggleTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.sp),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFEFF2F5), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: getTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: AppColors.uiBody,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 4.sp),
                  Text(
                    subtitle!,
                    style: getTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      lineHeight: 15,
                      color: AppColors.uiMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          CustomSwitch(
            value: value,
            onChanged: onChanged,
            width: 44,
            height: 22,
            activeTrackColor: AppColors.primarybutton,
            inactiveTrackColor: const Color(0xFFF3F6F6),
            inactiveThumbColor: AppColors.uiBorder,
            borderColor: const Color(0xFFD9E2E2),
          ),
        ],
      ),
    );
  }
}
