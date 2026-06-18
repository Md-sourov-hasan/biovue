import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:flutter/material.dart';

class HabitInsightCard extends StatelessWidget {
  const HabitInsightCard({
    super.key,
    required this.item,
  });

  final HabitInsightModel item;

  @override
  Widget build(BuildContext context) {
    final String description = item.description.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: item.backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: item.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: item.titleColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: appBoldStyle(
                    fontSize: 15.5,
                    lineHeight: 20,
                    color: item.titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description.isEmpty
                      ? 'Keep logging consistently to unlock deeper insights.'
                      : description,
                  style: appRegularStyle(
                    fontSize: 13.5,
                    lineHeight: 20,
                    color: const Color(0xFF2F3A4A),
                  ),
                ),
                if (item.footer != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.footer!,
                    style: appMediumStyle(
                      fontSize: 14,
                      lineHeight: 16,
                      color: item.footerColor,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
