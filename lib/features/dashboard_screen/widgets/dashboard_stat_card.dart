import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_data.dart';
import 'package:biovue/features/dashboard_screen/data/dashboard_models.dart';
import 'package:flutter/material.dart';

class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard({
    super.key,
    required this.stat,
    required this.height,
  });

  final DashboardStatModel stat;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: DashboardScreenVariables.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardScreenVariables.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          final iconDiameter =
              (availableHeight * 0.34).clamp(54.0, 64.0).toDouble();
          final valueFontSize =
              (availableHeight * 0.18).clamp(24.0, 31.0).toDouble();
          final titleFontSize =
              (availableHeight * 0.075).clamp(11.0, 13.0).toDouble();
          final largeGap = (availableHeight * 0.07).clamp(8.0, 12.0).toDouble();
          final smallGap = (availableHeight * 0.02).clamp(2.0, 6.0).toDouble();

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: iconDiameter,
                height: iconDiameter,
                decoration: BoxDecoration(
                  color: stat.iconBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  stat.icon,
                  color: stat.iconColor,
                  size: iconDiameter * 0.42,
                ),
              ),
              SizedBox(height: largeGap),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${stat.value}',
                  style: appBoldStyle(
                    fontSize: valueFontSize,
                    lineHeight: valueFontSize + 1,
                    color: DashboardScreenVariables.titleColor,
                  ),
                ),
              ),
              SizedBox(height: smallGap),
              Text(
                stat.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: appRegularStyle(
                  fontSize: titleFontSize,
                  lineHeight: titleFontSize + 3,
                  color: DashboardScreenVariables.subtitleColor,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
