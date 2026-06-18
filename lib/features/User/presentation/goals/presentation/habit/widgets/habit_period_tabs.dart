import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class HabitPeriodTabs extends StatelessWidget {
  const HabitPeriodTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = ['7 Days', '30 Days', '90 Days'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(labels.length, (index) {
          final bool selected = selectedIndex == index;
          return Padding(
            padding: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 8),
            child: InkWell(
              onTap: () => onChanged(index),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF3A6ECF)
                      : const Color(0xFFF1F5FA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF3A6ECF)
                        : const Color(0xFFD7E3F5),
                  ),
                ),
                child: Text(
                  labels[index],
                  style: appMediumStyle(
                    fontSize: 13,
                    lineHeight: 15,
                    color: selected ? Colors.white : const Color(0xFF4B5F79),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
