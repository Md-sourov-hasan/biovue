import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';

class FocusTrendsCard extends StatelessWidget {
  const FocusTrendsCard({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final String focusText = text.trim().isEmpty
        ? 'Keep logging each habit daily to unlock your focus trend insight.'
        : text.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8E5F6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110B1021),
            blurRadius: 14,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE9F0FF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: Color(0xFF2F67CF),
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Focus on Trends',
                  style: appBoldStyle(
                    fontSize: 16,
                    lineHeight: 22,
                    color: const Color(0xFF1F2C3E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  focusText,
                  style: appRegularStyle(
                    fontSize: 12.5,
                    lineHeight: 18,
                    color: const Color(0xFF4E6280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
