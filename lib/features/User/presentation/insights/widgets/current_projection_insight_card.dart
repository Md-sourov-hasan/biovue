import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/insights/models/insights_model.dart';
import 'package:biovue/features/User/presentation/insights/widgets/insight_tag_chip.dart';
import 'package:flutter/material.dart';

class CurrentProjectionInsightCard extends StatelessWidget {
  const CurrentProjectionInsightCard({
    super.key,
    required this.item,
    this.onTapAction,
  });

  final CurrentProjectionInsightModel item;
  final VoidCallback? onTapAction;

  @override
  Widget build(BuildContext context) {
    final bool showActionButton =
        item.ctaLabel.trim().isNotEmpty && onTapAction != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC9DBFA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InsightTagChip(
                label: item.priorityLabel,
                backgroundColor: const Color(0xFFFFDFDF),
                textColor: const Color(0xFFEA2323),
              ),
              const SizedBox(width: 8),
              InsightTagChip(
                label: item.categoryLabel,
                backgroundColor: const Color(0xFFCFF2D8),
                textColor: const Color(0xFF1AA448),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            style: appBoldStyle(
              fontSize: 35 / 2,
              lineHeight: 24,
              color: const Color(0xFF205EEA),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'WHY THIS MATTERS',
            style: appBoldStyle(
              fontSize: 17,
              lineHeight: 22,
              color: const Color(0xFF1F2C3E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.whyThisMatters,
            style: appRegularStyle(
              fontSize: 32 / 2,
              lineHeight: 24,
              color: const Color(0xFF3C4655),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFDDE6F8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expected Impact',
                  style: appSemiBoldStyle(
                    fontSize: 17,
                    lineHeight: 22,
                    color: const Color(0xFF263445),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.expectedImpact,
                  style: appMediumStyle(
                    fontSize: 15,
                    lineHeight: 22,
                    color: const Color(0xFF1454F5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Action Steps',
            style: appSemiBoldStyle(
              fontSize: 17,
              lineHeight: 22,
              color: const Color(0xFF1F2C3E),
            ),
          ),
          const SizedBox(height: 6),
          ...item.actionSteps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: Color(0xFF2067F4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: appRegularStyle(
                        fontSize: 31 / 2,
                        lineHeight: 22,
                        color: const Color(0xFF313A48),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1E8DE),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE4D4C0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 17,
                      color: Color(0xFFFD6A08),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'TRAINER\'S NOTE',
                      style: appBoldStyle(
                        fontSize: 17,
                        lineHeight: 22,
                        color: const Color(0xFF1F2C3E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '"${item.trainerNote}"',
                  style: appRegularStyle(
                    fontSize: 14,
                    lineHeight: 22,
                    color: const Color(0xFF313A48),
                  ),
                ),
              ],
            ),
          ),
          if (showActionButton) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onTapAction,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFF17A5A8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  '${item.ctaLabel}  ->',
                  style: appSemiBoldStyle(
                    fontSize: 18 / 1.2,
                    lineHeight: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
