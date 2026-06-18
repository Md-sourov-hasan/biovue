import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/insights/models/insights_model.dart';
import 'package:biovue/features/User/presentation/insights/widgets/impact_badge.dart';
import 'package:flutter/material.dart';

class ProjectionRiskCard extends StatelessWidget {
  const ProjectionRiskCard({
    super.key,
    required this.item,
  });

  final ProjectionRiskModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(14),
         border: Border.all(color: const Color(0xFFC9DBFA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: item.impactLevel == InsightImpactLevel.high
                      ? const Color(0xFFF2E7DB)
                      : const Color(0xFFDDF3E4),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              ImpactBadge(level: item.impactLevel),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            style: appMediumStyle(
              fontSize: 31 / 2,
              lineHeight: 20,
              color: const Color(0xFF273242),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.subtitle,
            style: appMediumStyle(
              fontSize: 24 / 2,
              lineHeight: 16,
              color: const Color(0xFF677486),
            ),
          ),
          const SizedBox(height: 8),
          ...item.points.map(
            (point) => Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 1),
                    height: 22,
                    width: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFFCFE2FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 14,
                      color: Color(0xFF4A8DFF),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      point,
                      style: appRegularStyle(
                        fontSize: 31 / 2,
                        lineHeight: 18,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
