import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_consistency_bar.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/habit_status_chip.dart';
import 'package:flutter/material.dart';

class HabitDashboardCard extends StatelessWidget {
  const HabitDashboardCard({
    super.key,
    required this.item,
    required this.onViewDetails,
  });

  final HabitDashboardItemModel item;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final bool onTrack = item.status == HabitStatusType.onTrack;
    final Color activeColor =
        onTrack ? AppColors.primarybutton : const Color(0xFFEF4444);
    final Color softTone =
        onTrack ? const Color(0xFFE8F7F1) : const Color(0xFFFFF1F2);
    final Color borderTone =
        onTrack ? const Color(0xFFC4E9D5) : const Color(0xFFFECACA);
    final String ratioText = item.ratioLabel.isEmpty
        ? '${item.consistencyDays}/7 Days'
        : item.ratioLabel;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9E6F6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110B1021),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: softTone,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderTone),
                ),
                child: Icon(item.icon, size: 22, color: activeColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: appBoldStyle(
                        fontSize: 16,
                        lineHeight: 22,
                        color: const Color(0xFF1F2C3E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.weeklyAverage.isEmpty
                          ? 'No average yet. Start logging today.'
                          : item.weeklyAverage,
                      style: appRegularStyle(
                        fontSize: 12,
                        lineHeight: 16,
                        color: const Color(0xFF5F7086),
                      ),
                    ),
                  ],
                ),
              ),
              HabitStatusChip(status: item.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'CONSISTENCY',
                style: appMediumStyle(
                  fontSize: 11.5,
                  lineHeight: 14,
                  color: const Color(0xFF66758A),
                ),
              ),
              const Spacer(),
              Text(
                ratioText,
                style: appMediumStyle(
                  fontSize: 11.5,
                  lineHeight: 14,
                  color: const Color(0xFF66758A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          HabitConsistencyBar(
            filled: item.consistencyDays,
            activeColor: activeColor,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CustomAppButton(
              text: 'Open Details',
              onPressed: onViewDetails,
              fillColor: const Color(0xFF3A6ECF),
              textColor: Colors.white,
              suffixIcon: null,
              fontSize: 13.5,
              radious: 10,
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}
