import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class SettingsAccountTile extends StatelessWidget {
  const SettingsAccountTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F4F8),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 18, color: const Color(0xFF5D6A7B)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appSemiBoldStyle(
                      fontSize: 18 / 1.2,
                      lineHeight: 18,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  const SizedBox(height: 1),
                  // Text(
                  //   subtitle,
                  //   style: appRegularStyle(
                  //     fontSize: 12,
                  //     lineHeight: 16,
                  //     color: AppColors.uiMuted,
                  //   ),
                  // ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: Color(0xFF8A96A6),
            ),
          ],
        ),
      ),
    );
  }
}
