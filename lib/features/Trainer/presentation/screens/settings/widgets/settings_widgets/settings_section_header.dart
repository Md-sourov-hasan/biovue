import 'package:flutter/material.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class SettingsSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SettingsSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: getTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            lineHeight: 22,
            color: AppColors.uiTitle,
          ),
        ),
        const Spacer(),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionLabel!,
              style: getTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                lineHeight: 16,
                color: AppColors.primarybutton,
              ),
            ),
          ),
      ],
    );
  }
}
