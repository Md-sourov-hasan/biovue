import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/models/habit_model.dart';
import 'package:flutter/material.dart';

class HabitStatusChip extends StatelessWidget {
  const HabitStatusChip({
    super.key,
    required this.status,
  });

  final HabitStatusType status;

  @override
  Widget build(BuildContext context) {
    final isOnTrack = status == HabitStatusType.onTrack;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isOnTrack ? const Color(0xFFE7F7EE) : const Color(0xFFFFEFF1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isOnTrack ? const Color(0xFFBEE8CF) : const Color(0xFFFECACA),
        ),
      ),
      child: Text(
        isOnTrack ? 'On Track' : 'Needs Attention',
        style: appMediumStyle(
          fontSize: 10.5,
          lineHeight: 12,
          color: isOnTrack ? const Color(0xFF17803D) : const Color(0xFFDC2626),
        ),
      ),
    );
  }
}
