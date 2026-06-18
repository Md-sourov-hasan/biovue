import 'dart:math';
import 'package:biovue/features/User/presentation/dashboard/models/user_overview_chart_model.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

/// Returns a label for a chart data point.
/// - For ≤7 data points (weekly): uses the API label (e.g., "Mon").
/// - For >7 data points (monthly/90 days): computes the real date as "DD MMM".
String _chartLabel(List<ChartSeries> charts, int index) {
  if (charts.length <= 7) {
    return charts[index].label.split(' ')[0];
  }
  // Compute date: last entry = today, first entry = today - (length-1) days
  final today = DateTime.now();
  final startDate = today.subtract(Duration(days: charts.length - 1));
  final date = startDate.add(Duration(days: index));
  return '${date.day} ${_monthNames[date.month - 1]}';
}

/// Returns a set of indices at which labels should be shown for bar charts.
/// Guarantees max 5 labels, evenly spaced across the data.
Set<int> _barChartLabelIndices(int totalCount) {
  if (totalCount <= 7) {
    return List.generate(totalCount, (i) => i).toSet();
  }
  const maxLabels = 5;
  final step = (totalCount - 1) / (maxLabels - 1);
  final indices = <int>{};
  for (int i = 0; i < maxLabels; i++) {
    indices.add((i * step).round());
  }
  debugPrint("BarChart label indices ($totalCount items): $indices");
  return indices;
}

class WeightProgressChart extends StatelessWidget {
  const WeightProgressChart({super.key, required this.charts});

  final List<ChartSeries> charts;

  @override
  Widget build(BuildContext context) {
    List<FlSpot> weightSpots = [];
    double minWeight = double.infinity;
    double maxWeight = double.negativeInfinity;

    for (int i = 0; i < charts.length; i++) {
      if (charts[i].weight != null) {
        final w = charts[i].weight!;
        weightSpots.add(FlSpot(i.toDouble(), w));
        if (w < minWeight) minWeight = w;
        if (w > maxWeight) maxWeight = w;
      }
    }

    if (weightSpots.isEmpty ||
        minWeight == double.infinity ||
        maxWeight == double.negativeInfinity) {
      minWeight = 0;
      maxWeight = 100;
      weightSpots = [];
    } else {
      minWeight = 0; // Force 0-baseline
      maxWeight = maxWeight * 1.15; // 15% padding
    }

    return SizedBox(
      height: 180,
      width: double.infinity,
      child: LineChart(
        LineChartData(
          clipData: const FlClipData.all(),
          minX: 0,
          maxX: charts.isEmpty ? 0 : (charts.length - 1).toDouble(),
          minY: minWeight,
          maxY: maxWeight,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: (maxWeight - minWeight) / 4,
            verticalInterval:
                charts.length > 7 ? (charts.length / 4).ceilToDouble() : 1,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: Color(0xFFE8EDF5), strokeWidth: 1),
            getDrawingVerticalLine: (_) =>
                const FlLine(color: Color(0xFFE8EDF5), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                interval: max(1.0, (maxWeight - minWeight) / 4),
                getTitlesWidget: (value, _) => Text(
                  value.toInt().toString(),
                  style: appTextStyle(
                    fontSize: 10,
                    lineHeight: 12,
                    color: const Color(0xFF8A95A9),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval:
                    charts.length > 7 ? (charts.length / 4).ceilToDouble() : 1,
                getTitlesWidget: (value, _) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= charts.length) return const SizedBox();
                  final text = _chartLabel(charts, idx);
                  debugPrint("Weight Label: idx=$idx, text=$text");
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      text,
                      style: appTextStyle(
                        fontSize: 9,
                        lineHeight: 12,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              preventCurveOverShooting: true,
              color: const Color(0xFF72D673),
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF8CE68D).withValues(alpha: 0.6),
                    const Color(0xFF8CE68D).withValues(alpha: 0.05),
                  ],
                ),
              ),
              spots: weightSpots,
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityChart extends StatelessWidget {
  const ActivityChart({super.key, required this.charts});

  final List<ChartSeries> charts;

  @override
  Widget build(BuildContext context) {
    double maxSteps = 0;
    for (var series in charts) {
      if (series.steps > maxSteps) maxSteps = series.steps.toDouble();
    }
    // Ensure we have a reasonable maxY and interval
    final double dynamicMaxY =
        maxSteps == 0 ? 4000 : (maxSteps * 1.15).ceilToDouble();
    final double dynamicInterval = (dynamicMaxY / 4).ceilToDouble();

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: dynamicMaxY,
              minY: 0,
              alignment: BarChartAlignment.spaceBetween,
              groupsSpace: 0, // Let alignment handle spacing
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: dynamicInterval,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: Color(0xFFE8EDF5), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                show: true,
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: dynamicInterval,
                    getTitlesWidget: (value, _) => Text(
                      value < 1000
                          ? value.toInt().toString()
                          : '${(value / 1000).toStringAsFixed(1)}k',
                      style: appTextStyle(
                        fontSize: 10,
                        lineHeight: 12,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: charts.length > 7
                        ? (charts.length / 4).ceilToDouble()
                        : 1,
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= charts.length)
                        return const SizedBox();
                      final showIndices = _barChartLabelIndices(charts.length);
                      if (!showIndices.contains(idx)) return const SizedBox();
                      final text = _chartLabel(charts, idx);
                      debugPrint("Activity Label: idx=$idx, text=$text");
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          text,
                          style: appTextStyle(
                            fontSize: 9,
                            lineHeight: 12,
                            color: const Color(0xFF8A95A9),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: charts.isEmpty
                  ? []
                  : List.generate(charts.length, (index) {
                      final steps = charts[index].steps.toDouble();
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: steps,
                            width: charts.length <= 7
                                ? 12
                                : charts.length < 30
                                    ? 6
                                    : charts.length < 90
                                        ? 3.5
                                        : 1.5,
                            borderRadius: BorderRadius.zero,
                            color: const Color(0xFFAEE7B2),
                          ),
                        ],
                      );
                    }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _LegendDot(color: Color(0xFFAEE7B2), label: 'Steps'),
            SizedBox(width: 8),
          ],
        ),
      ],
    );
  }
}

class NutritionChart extends StatelessWidget {
  const NutritionChart({super.key, required this.charts});

  final List<ChartSeries> charts;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: 100,
              minY: 0,
              alignment: BarChartAlignment.spaceBetween,
              groupsSpace: 0, // Let alignment handle spacing
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 20,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: Color(0xFFE8EDF5), strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 20,
                    getTitlesWidget: (value, _) => Text(
                      '${value.toInt()}%',
                      style: appTextStyle(
                        fontSize: 10,
                        lineHeight: 12,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: charts.length > 7
                        ? (charts.length / 4).ceilToDouble()
                        : 1,
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= charts.length)
                        return const SizedBox();
                      final showIndices = _barChartLabelIndices(charts.length);
                      if (!showIndices.contains(idx)) return const SizedBox();
                      final text = _chartLabel(charts, idx);
                      debugPrint("Nutrition Label: idx=$idx, text=$text");
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          text,
                          style: appTextStyle(
                            fontSize: 9,
                            lineHeight: 12,
                            color: const Color(0xFF8A95A9),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: charts.isEmpty
                  ? []
                  : List.generate(charts.length, (index) {
                      final c = charts[index].nutrition;
                      final total = c.protein + c.carbs + c.fats;

                      double pPct = total == 0 ? 0 : (c.protein / total) * 100;
                      double cPct = total == 0 ? 0 : (c.carbs / total) * 100;

                      return BarChartGroupData(
                        x: index,
                        barsSpace: 0,
                        barRods: [
                          BarChartRodData(
                            toY: total == 0 ? 0 : 100,
                            width: charts.length <= 7
                                ? 12
                                : charts.length < 30
                                    ? 6
                                    : charts.length < 90
                                        ? 3.5
                                        : 1.5,
                            rodStackItems: total == 0
                                ? []
                                : [
                                    BarChartRodStackItem(
                                        0, pPct, const Color(0xFF3BA56F)),
                                    BarChartRodStackItem(pPct, pPct + cPct,
                                        const Color(0xFF6CB8F0)),
                                    BarChartRodStackItem(pPct + cPct, 100,
                                        const Color(0xFFF39A4E)),
                                  ],
                            borderRadius: BorderRadius.zero,
                          ),
                        ],
                      );
                    }),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            _LegendDot(color: Color(0xFF3BA56F), label: 'Protein'),
            SizedBox(width: 12),
            _LegendDot(color: Color(0xFF6CB8F0), label: 'Carbs'),
            SizedBox(width: 12),
            _LegendDot(color: Color(0xFFF39A4E), label: 'Fats'),
          ],
        ),
      ],
    );
  }
}

class SleepPatternChart extends StatelessWidget {
  const SleepPatternChart({super.key, required this.charts});

  final List<ChartSeries> charts;

  @override
  Widget build(BuildContext context) {
    List<FlSpot> sleepSpots = [];
    double minSleep = double.infinity;
    double maxSleep = double.negativeInfinity;

    for (int i = 0; i < charts.length; i++) {
      final hours = charts[i].sleepHours;
      sleepSpots.add(FlSpot(i.toDouble(), hours));
      if (hours < minSleep) minSleep = hours;
      if (hours > maxSleep) maxSleep = hours;
    }

    if (sleepSpots.isEmpty || maxSleep == 0) {
      minSleep = 0;
      maxSleep = 10;
      sleepSpots = [];
    } else {
      minSleep = 0; // Force 0-baseline
      maxSleep = max(
          10,
          (maxSleep * 1.25)
              .ceilToDouble()); // Ensure at least 10 and some padding
    }

    return SizedBox(
      height: 180,
      width: double.infinity,
      child: LineChart(
        LineChartData(
          clipData: const FlClipData.all(),
          minX: 0,
          maxX: charts.isEmpty ? 0 : (charts.length - 1).toDouble(),
          minY: minSleep,
          maxY: maxSleep,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxSleep / 4,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: Color(0xFFE8EDF5), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                interval: maxSleep / 4,
                getTitlesWidget: (value, _) => Text(
                  value.toInt().toString(),
                  style: appTextStyle(
                    fontSize: 10,
                    lineHeight: 12,
                    color: const Color(0xFF8A95A9),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval:
                    charts.length > 7 ? (charts.length / 4).ceilToDouble() : 1,
                getTitlesWidget: (value, _) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= charts.length) return const SizedBox();
                  final text = _chartLabel(charts, idx);
                  debugPrint("Sleep Label: idx=$idx, text=$text");
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      text,
                      style: appTextStyle(
                        fontSize: 9,
                        lineHeight: 12,
                        color: const Color(0xFF8A95A9),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              preventCurveOverShooting: true,
              color: const Color(0xFF8BE28F),
              barWidth: 2,
              dotData: const FlDotData(show: false),
              dashArray: const [4, 4],
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFA8EBA9).withValues(alpha: 0.4),
                    const Color(0xFFA8EBA9).withValues(alpha: 0.05),
                  ],
                ),
              ),
              spots: sleepSpots,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 6,
          width: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: appTextStyle(
            fontSize: 10,
            lineHeight: 12,
            color: const Color(0xFF708096),
          ),
        ),
      ],
    );
  }
}
