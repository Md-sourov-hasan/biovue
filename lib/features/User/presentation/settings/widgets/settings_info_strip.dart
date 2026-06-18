import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class SettingsInfoStrip extends StatelessWidget {
  const SettingsInfoStrip({
    super.key,
    required this.text,
    required this.bg,
    required this.border,
    required this.icon,
    required this.iconColor,
    required this.textColor,
  });

  final String text;
  final Color bg;
  final Color border;
  final IconData icon;
  final Color iconColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primarybutton),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: appRegularStyle(
                fontSize: 12,
                lineHeight: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
