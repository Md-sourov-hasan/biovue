import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CoachGuidanceNoteCard extends StatelessWidget {
  const CoachGuidanceNoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFDFF2F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC4E6F1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 30,
            width: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF08B2C2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              LucideIcons.heart,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Coach Guidance Note',
                  style: appSemiBoldStyle(
                    fontSize: 18 / 1.2,
                    lineHeight: 18,
                    color: const Color(0xFF253041),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your coach reviews these goals regularly. Adjustments may occur as your habits evolve or as your biological markers respond to these targets. This is a collaborative roadmap designed for sustainable wellness.',
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 19,
                    color: const Color(0xFF4D5C6F),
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
