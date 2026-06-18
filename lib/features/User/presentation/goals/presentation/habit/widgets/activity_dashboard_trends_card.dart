import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/chart_axis_label_helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ActivityDashboardTrendsCard extends StatelessWidget {
  const ActivityDashboardTrendsCard({
    super.key,
    required this.points,
    required this.labels,
    required this.maxY,
    required this.legend,
    required this.title,
    required this.subtitle,
  });

  final List<double> points;
  final List<String> labels;
  final double maxY;
  final String legend;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final safeMaxY = maxY <= 0 ? 3600.0 : maxY;
    final effectivePoints = points.isEmpty ? const [0.0] : points;
    final effectiveLabels = labels.isEmpty
        ? normalizeChartLabels(const [], effectivePoints.length)
        : normalizeChartLabels(labels, effectivePoints.length);
    final labelWidth = compactAxisLabelWidth(effectiveLabels.length);
    final barWidth = compactBarWidth(effectivePoints.length);
    final bars = List.generate(effectivePoints.length, (index) {
      final value = index < points.length ? points[index] : 0.0;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: value.clamp(0.0, safeMaxY),
            width: barWidth,
            borderRadius: BorderRadius.zero,
            color: const Color(0xFFAEE7B2),
          ),
        ],
      );
    });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC7D9FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE9FC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.directions_walk_outlined,
                  color: Color(0xFF2464EA),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: appBoldStyle(
                  fontSize: 16,
                  lineHeight: 20,
                  color: const Color(0xFF1F2C3E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: appRegularStyle(
              fontSize: 11,
              lineHeight: 14,
              color: const Color(0xFF8A95A5),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceBetween,
                minY: 0,
                maxY: safeMaxY,
                groupsSpace: 0,
                barGroups: bars,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: safeMaxY / 4,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Color(0xFFE5EAF2), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: safeMaxY / 4,
                      getTitlesWidget: (value, _) => Text(
                        value.toInt().toString(),
                        style: appRegularStyle(
                          fontSize: 10,
                          lineHeight: 12,
                          color: const Color(0xFF8A95A5),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= effectiveLabels.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 6,
                          child: SizedBox(
                            width: labelWidth,
                            child: Text(
                              compactAxisLabel(
                                index: index,
                                labels: effectiveLabels,
                              ),
                              style: appRegularStyle(
                                fontSize: 10,
                                lineHeight: 12,
                                color: const Color(0xFF8A95A5),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  color: const Color(0xFFAEE7B2),
                ),
                const SizedBox(width: 6),
                Text(
                  legend,
                  style: appRegularStyle(
                    fontSize: 10,
                    lineHeight: 12,
                    color: const Color(0xFF4B5563),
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
