import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class SupportSectionTitle extends StatelessWidget {
  const SupportSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                color: const Color(0xFFE6DEFF),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF6D39EA),
                size: 12,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: appSemiBoldStyle(
                fontSize: 16,
                lineHeight: 20,
                color: AppColors.uiTitle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: appRegularStyle(
            fontSize: 12,
            lineHeight: 18,
            color: AppColors.uiMuted,
          ),
        ),
      ],
    );
  }
}
