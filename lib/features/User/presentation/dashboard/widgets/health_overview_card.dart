import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';
import 'package:flutter/material.dart';

class HealthOverviewCard extends StatelessWidget {
  const HealthOverviewCard({super.key, required this.item});

  final DashboardHealthItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2EAF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: appSemiBoldStyle(
                    fontSize: 14,
                    lineHeight: 20,
                    color: const Color(0xFF1F2A39),
                  ),
                ),
              ),
              Text(
                item.value,
                style: appSemiBoldStyle(
                  fontSize: 24,
                  lineHeight: 24,
                  color: item.valueColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.status,
            style: appRegularStyle(
              fontSize: 15,
              lineHeight: 20,
              color: const Color(0xFF169F96),
            ),
          ),
          if (item.plan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.plan,
              style: appMediumStyle(
                fontSize: 16,
                lineHeight: 20,
                color: const Color(0xFF2468F5),
              ),
            ),
          ],
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.note,
              style: appRegularStyle(
                fontSize: 12,
                lineHeight: 18,
                color: const Color(0xFF7E39EF),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
