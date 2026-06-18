import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/insights/models/insights_model.dart';
import 'package:flutter/material.dart';

class ProjectionUsageDialog extends StatelessWidget {
  const ProjectionUsageDialog({
    super.key,
    required this.usage,
    required this.onClose,
  });

  final ProjectionUsageModel usage;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE4E8EF)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Projection Usage',
                    style: appBoldStyle(
                      fontSize: 34 / 2,
                      lineHeight: 24,
                      color: const Color(0xFF7A41F3),
                    ),
                  ),
                ),
                InkWell(
                  onTap: onClose,
                  child: const Icon(
                    Icons.cancel_outlined,
                    size: 22,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Track how many AI projections you\'ve used this cycle',
              style: appRegularStyle(
                fontSize: 15 / 1.2,
                lineHeight: 20,
                color: const Color(0xFF5F6A73),
              ),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: usage.progress.clamp(0, 1),
                minHeight: 8,
                backgroundColor: const Color(0xFFE2E4E7),
                color: const Color(0xFF149A94),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'You\'ve used ${usage.used} of ${usage.total} projections',
                    style: appMediumStyle(
                      fontSize: 15 / 1.2,
                      lineHeight: 18,
                      color: const Color(0xFF202A36),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F2F4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: Color(0xFF111827),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Resets in ${usage.resetsInDays} days',
                        style: appMediumStyle(
                          fontSize: 13,
                          lineHeight: 16,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Last projection: ${usage.lastProjectionLabel}',
              style: appSemiBoldStyle(
                fontSize: 30 / 2,
                lineHeight: 22,
                color: const Color(0xFF0B8F87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showProjectionUsageDialog(
  BuildContext context,
  ProjectionUsageModel usage,
) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.3),
    builder: (_) => ProjectionUsageDialog(
      usage: usage,
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}
