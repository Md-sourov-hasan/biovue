import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/chart_axis_label_helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HydrationProgressChartCard extends StatelessWidget {
  const HydrationProgressChartCard({
    super.key,
    required this.points,
    required this.labels,
  });

  final List<double> points;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final effectivePoints = points.isEmpty ? const [0.0] : points;
    final effectiveLabels =
        normalizeChartLabels(labels, effectivePoints.length);
    final labelWidth = compactAxisLabelWidth(effectiveLabels.length);
    final spots = effectivePoints
        .asMap()
        .entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
        .toList();
    final maxX = effectivePoints.length > 1
        ? (effectivePoints.length - 1).toDouble()
        : 1.0;
    final maxY = effectivePoints.isEmpty
        ? 14.0
        : (effectivePoints.reduce((a, b) => a > b ? a : b) + 2)
            .clamp(2.0, 30.0);

    return Container(
      width: double.infinity,
      height: 225,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC7D9FA)),
      ),
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: maxX,
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 2,
            verticalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: const Color(0xFFE5E7EB),
              strokeWidth: 1,
            ),
            getDrawingVerticalLine: (value) => FlLine(
              color: const Color(0xFFE5E7EB),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              left: BorderSide(color: Color(0xFF9CA3AF), width: 1),
              bottom: BorderSide(color: Color(0xFF9CA3AF), width: 1),
              right: BorderSide(color: Colors.transparent),
              top: BorderSide(color: Colors.transparent),
            ),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2,
                reservedSize: 22,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= effectiveLabels.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 4,
                    child: SizedBox(
                      width: labelWidth,
                      child: Text(
                        compactAxisLabel(index: index, labels: effectiveLabels),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              barWidth: 2,
              color: const Color(0xFF10B981),
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x5534D399),
                    Color(0x1534D399),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
