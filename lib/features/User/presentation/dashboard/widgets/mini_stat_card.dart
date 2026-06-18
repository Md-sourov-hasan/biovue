import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';
import 'package:flutter/material.dart';

class MiniStatCard extends StatelessWidget {
  const MiniStatCard({super.key, required this.item});

  final DashboardMiniStat item;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBDBFA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: appMediumStyle(
                fontSize: 12,
                lineHeight: 14,
                color: const Color(0xFF6F7A8E),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECF2FF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child:
                      Icon(item.icon, color: const Color(0xFF2C66F0), size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  item.value,
                  style: appBoldStyle(
                    fontSize: 22,
                    lineHeight: 22,
                    color: item.valueColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.subtitle,
              style: appMediumStyle(
                fontSize: 13,
                lineHeight: 18,
                color: const Color(0xFF0EA65E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
