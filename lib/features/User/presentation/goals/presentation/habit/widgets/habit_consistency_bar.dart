import 'package:flutter/material.dart';

class HabitConsistencyBar extends StatelessWidget {
  const HabitConsistencyBar({
    super.key,
    required this.filled,
    this.total = 7,
    this.activeColor = const Color(0xFF0F9D90),
    this.inactiveColor = const Color(0xFFE4E8EE),
  });

  final int filled;
  final int total;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (index) {
        final isFilled = index < filled;
        return Expanded(
          child: Container(
            height: 7,
            margin: EdgeInsets.only(right: index == total - 1 ? 0 : 5),
            decoration: BoxDecoration(
              color: isFilled ? activeColor : inactiveColor,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        );
      }),
    );
  }
}
