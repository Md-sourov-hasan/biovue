import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';
import 'package:flutter/material.dart';

class FocusCard extends StatelessWidget {
  const FocusCard({super.key, required this.item});

  final DashboardFocusItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC9DBFA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 30,
            width: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, size: 16, color: const Color(0xFF3C7DF4)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: appBoldStyle(
                          fontSize: 16,
                          lineHeight: 24,
                          color: const Color(0xFF283548),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE3E3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.priority,
                        style: appRegularStyle(
                          fontSize: 12,
                          lineHeight: 14,
                          color: const Color(0xFFEF2A2A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 18,
                    color: const Color(0xFF4D5A6D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
