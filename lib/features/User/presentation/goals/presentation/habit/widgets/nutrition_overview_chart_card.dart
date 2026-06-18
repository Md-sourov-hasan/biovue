import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/chart_axis_label_helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class NutritionOverviewChartCard extends StatelessWidget {
  const NutritionOverviewChartCard({
    super.key,
    required this.proteinPercentages,
    required this.carbsPercentages,
    required this.fatsPercentages,
    required this.labels,
  });

  final List<double> proteinPercentages;
  final List<double> carbsPercentages;
  final List<double> fatsPercentages;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final pointCount = _resolvePointCount(
      proteinPercentages,
      carbsPercentages,
      fatsPercentages,
      labels,
    );
    final effectiveLabels = _normalizeLabels(labels, pointCount);
    final labelWidth = compactAxisLabelWidth(pointCount);
    final barWidth = compactBarWidth(pointCount);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD3DAE3)),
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
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.fastfood_outlined,
                  color: Color(0xFF5B8CEB),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nutrition Overview',
                      style: appMediumStyle(
                        fontSize: 18 / 1.2,
                        lineHeight: 18,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      'Based on logged meals and nutrition quality',
                      style: appRegularStyle(
                        fontSize: 11,
                        lineHeight: 14,
                        color: const Color(0xFF8A95A5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 130,
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: 100,
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 20,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: const Color(0xFFD7DDE5),
                    strokeWidth: 1,
                    dashArray: const [2, 2],
                  ),
                ),
                borderData: FlBorderData(show: false),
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
                      interval: 20,
                      reservedSize: 20,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}%',
                          style: appRegularStyle(
                            fontSize: 8,
                            lineHeight: 10,
                            color: const Color(0xFF6B7280),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= effectiveLabels.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 8,
                          child: SizedBox(
                            width: labelWidth,
                            child: Text(
                              compactAxisLabel(
                                  index: index, labels: effectiveLabels),
                              style: appRegularStyle(
                                fontSize: 9,
                                lineHeight: 12,
                                color: const Color(0xFF6B7280),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(pointCount, (index) {
                  final protein = proteinPercentages.length > index
                      ? proteinPercentages[index]
                      : 0.0;
                  final carbs = carbsPercentages.length > index
                      ? carbsPercentages[index]
                      : 0.0;
                  final fats = fatsPercentages.length > index
                      ? fatsPercentages[index]
                      : 0.0;

                  final proteinEnd = protein;
                  final carbsEnd = proteinEnd + carbs;
                  final fatsEnd = carbsEnd + fats;

                  return BarChartGroupData(
                    x: index,
                    barsSpace: 0,
                    barRods: [
                      BarChartRodData(
                        toY: fatsEnd > 0 ? (fatsEnd < 100 ? fatsEnd : 100) : 10,
                        width: barWidth,
                        borderRadius: BorderRadius.zero,
                        rodStackItems: [
                          if (protein > 0)
                            BarChartRodStackItem(
                                0, proteinEnd, const Color(0xFF3FA86E)),
                          if (carbs > 0)
                            BarChartRodStackItem(
                                proteinEnd, carbsEnd, const Color(0xFF8FC4E8)),
                          if (fats > 0)
                            BarChartRodStackItem(
                                carbsEnd, fatsEnd, const Color(0xFFF49A49)),
                        ],
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(color: Color(0xFF3FA86E), label: 'Protin'),
              SizedBox(width: 10),
              _LegendDot(color: Color(0xFF8FC4E8), label: 'Carbs'),
              SizedBox(width: 10),
              _LegendDot(color: Color(0xFFF49A49), label: 'Fats'),
            ],
          ),
        ],
      ),
    );
  }
}

int _resolvePointCount(
  List<double> proteinPercentages,
  List<double> carbsPercentages,
  List<double> fatsPercentages,
  List<String> labels,
) {
  final count = [
    proteinPercentages.length,
    carbsPercentages.length,
    fatsPercentages.length,
    labels.length,
  ].reduce((value, element) => value > element ? value : element);
  return count == 0 ? 1 : count;
}

List<String> _normalizeLabels(List<String> labels, int targetLength) {
  if (labels.isEmpty) {
    return List<String>.generate(targetLength, (index) => '${index + 1}');
  }
  if (labels.length >= targetLength) {
    return labels.take(targetLength).toList();
  }
  final padded = List<String>.from(labels);
  while (padded.length < targetLength) {
    padded.add('${padded.length + 1}');
  }
  return padded;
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
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: appRegularStyle(
            fontSize: 9,
            lineHeight: 11,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}
