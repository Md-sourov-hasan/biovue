import 'package:flutter/material.dart';

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  final Color borderColor;
  final Color backgroundColor;
  final bool compact;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.accentColor = const Color(0xFF6B5BFF),
    this.borderColor = const Color(0xFFE1ECEB),
    this.backgroundColor = Colors.white,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final double iconSize = compact ? 40 : 44;
    final double iconInnerSize = compact ? 20 : 22;
    final EdgeInsets padding = compact
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
        : const EdgeInsets.all(20);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: backgroundColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: iconSize,
              width: iconSize,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(iconSize / 2.2),
              ),
              child: Icon(
                icon,
                color: accentColor,
                size: iconInnerSize,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2D2E),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF6B7A7B),
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
