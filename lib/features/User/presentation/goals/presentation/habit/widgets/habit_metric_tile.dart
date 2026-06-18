import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:flutter/material.dart';

class HabitMetricTile extends StatelessWidget {
  const HabitMetricTile({
    super.key,
    required this.metric,
    this.backgroundColor = Colors.white,
  });

  final HabitMetricModel metric;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD7E3F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.title,
            style: appMediumStyle(
              fontSize: 12,
              lineHeight: 14,
              color: const Color(0xFF5F7086),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            metric.value,
            style: appBoldStyle(
              fontSize: 18,
              lineHeight: 22,
              color: metric.valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
