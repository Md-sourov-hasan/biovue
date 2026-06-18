import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/insights/models/insights_model.dart';
import 'package:flutter/material.dart';

class ImpactBadge extends StatelessWidget {
  const ImpactBadge({
    super.key,
    required this.level,
  });

  final InsightImpactLevel level;

  @override
  Widget build(BuildContext context) {
    final isHigh = level == InsightImpactLevel.high;
    final background =
        isHigh ? const Color(0xFFFFE7EB) : const Color(0xFFE1F5E8);
    final border = isHigh ? const Color(0xFFFF7285) : const Color(0xFF6AD496);
    final text = isHigh ? 'HIGH Impact' : 'MODERATE IMPACT';
    final color = isHigh ? const Color(0xFFF23A54) : const Color(0xFF1FA35B);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        text,
        style: appMediumStyle(
          fontSize: 10,
          lineHeight: 11,
          color: color,
        ),
      ),
    );
  }
}
