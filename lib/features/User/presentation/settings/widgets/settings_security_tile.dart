import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class SettingsSecurityTile extends StatelessWidget {
  const SettingsSecurityTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.trailingLabel,
    required this.icon,
    this.isDanger = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String trailingLabel;
  final IconData icon;
  final bool isDanger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? const Color(0xFFEF4444) : const Color(0xFF00A9DA);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Container(
              // height: 34,
              // width: 34,
              // decoration: BoxDecoration(
              //   color:
              //       isDanger ? const Color(0xFFFFE9EA) : const Color(0xFFEAF2FF),
              //   borderRadius: BorderRadius.circular(9),
              // ),
              child: Icon(icon, size: 25, color: color),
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
                      lineHeight: 17,
                      color: const Color(0xFF253041),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: appRegularStyle(
                      fontSize: 12,
                      lineHeight: 14,
                      color: const Color(0xFF6F7D8F),
                    ),
                  ),
                ],
              ),
            ),
            if (trailingLabel.isNotEmpty)
              Text(
                trailingLabel,
                textAlign: TextAlign.right,
                style: appMediumStyle(
                  fontSize: 13,
                  lineHeight: 15,
                  color: isDanger
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF00A9DA),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
