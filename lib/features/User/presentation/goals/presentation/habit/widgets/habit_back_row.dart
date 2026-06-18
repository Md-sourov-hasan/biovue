import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class HabitBackRow extends StatelessWidget {
  const HabitBackRow({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_back, size: 18, color: Color(0xFF4A5565)),
          const SizedBox(width: 8),
          Text(
            label,
            style: appMediumStyle(
              fontSize: 13,
              lineHeight: 16,
              color: const Color(0xFF4A5565),
            ),
          ),
        ],
      ),
    );
  }
}
