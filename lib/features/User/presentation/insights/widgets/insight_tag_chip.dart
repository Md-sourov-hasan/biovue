import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class InsightTagChip extends StatelessWidget {
  const InsightTagChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: appMediumStyle(
          fontSize: 13,
          lineHeight: 16,
          color: textColor,
        ),
      ),
    );
  }
}
