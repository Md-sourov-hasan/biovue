import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/utils/constants/colors.dart';

class ProgressTrendDetailScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? tag;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final Widget? headerBottom;
  final Widget chart;

  const ProgressTrendDetailScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.chart,
    this.tag,
    this.headerBottom,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.sp, 16.sp, 18.sp, 24.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 34.sp,
                    height: 34.sp,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(12.sp),
                    ),
                    child: Icon(icon, color: iconColor, size: 18.sp),
                  ),
                  SizedBox(width: 10.sp),
                  Expanded(
                    child: Text(
                      title,
                      style: getTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        lineHeight: 22,
                        color: AppColors.uiTitle,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(20.sp),
                    child: Icon(Icons.close, size: 18.sp),
                  ),
                ],
              ),
              SizedBox(height: 6.sp),
              Text(
                subtitle,
                style: getTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  lineHeight: 16,
                  color: AppColors.uiSubtitle,
                ),
              ),
              if (tag != null) ...[
                SizedBox(height: 6.sp),
                Text(
                  tag!,
                  style: getTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    lineHeight: 16,
                    color: const Color(0xFF6D5EF6),
                  ),
                ),
              ],
              if (headerBottom != null) ...[
                SizedBox(height: 12.sp),
                headerBottom!,
              ],
              SizedBox(height: 12.sp),
              Expanded(
                child: ProgressTrendChartCard(child: chart),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProgressTrendChartCard extends StatelessWidget {
  final Widget child;

  const ProgressTrendChartCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(color: AppColors.uiBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.uiCardShadow,
            blurRadius: 8.sp,
            offset: Offset(0, 4.sp),
          ),
        ],
      ),
      child: child,
    );
  }
}

class TrendLineChart extends StatelessWidget {
  final List<FlSpot> spots;
  final List<String> labels;
  final double minY;
  final double maxY;
  final double? goalY;
  final String? goalLabel;
  final Color lineColor;
  final Color fillColor;
  final List<Color>? lineGradient;
  final List<Color>? fillGradient;

  const TrendLineChart({
    super.key,
    required this.spots,
    required this.labels,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.fillColor,
    this.lineGradient,
    this.fillGradient,
    this.goalY,
    this.goalLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Fixed Y-Axis
        SizedBox(
          width: 34.sp,
          child: LineChart(
            LineChartData(
              minY: minY,
              maxY: maxY,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                show: true,
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34.sp,
                    interval: max(1.0, (maxY - minY) / 4),
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toStringAsFixed(0),
                        style: getTextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          lineHeight: 12,
                          color: AppColors.uiMuted,
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                    spots: [],
                    isCurved: false,
                    dotData: const FlDotData(show: false)),
              ],
            ),
          ),
        ),
        // Scrollable Chart Content
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: max(
                MediaQuery.of(context).size.width - 70.sp,
                labels.length * 44.0,
              ),
              child: LineChart(
                LineChartData(
                  minX: 0.0,
                  maxX: (labels.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: max(0.1, (maxY - minY) / 4),
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.uiBorder,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(top: 6.sp),
                            child: Text(
                              labels[index],
                              style: getTextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                lineHeight: 12,
                                color: AppColors.uiMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: goalY == null
                        ? []
                        : [
                            HorizontalLine(
                              y: goalY!,
                              color: AppColors.uiMuted,
                              strokeWidth: 1,
                              dashArray: [4, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight,
                                style: getTextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                  lineHeight: 12,
                                  color: AppColors.uiMuted,
                                ),
                                labelResolver: (_) => goalLabel ?? "Goal",
                              ),
                            ),
                          ],
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      barWidth: 2,
                      color: lineGradient == null ? lineColor : null,
                      gradient: lineGradient == null
                          ? null
                          : LinearGradient(
                              colors: lineGradient!,
                            ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: fillGradient == null ? fillColor : null,
                        gradient: fillGradient == null
                            ? null
                            : LinearGradient(
                                colors: fillGradient!,
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                      ),
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TrendChartShimmer extends StatelessWidget {
  final double height;
  final double widthFactor;

  const TrendChartShimmer({
    super.key,
    required this.height,
    this.widthFactor = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth * widthFactor;
        return Align(
          alignment: Alignment.center,
          child: SizedBox(
            height: height.sp,
            width: width,
            child: AppShimmer(
              child: Padding(
                padding: EdgeInsets.all(12.sp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _ShimmerLine(widthFactor: 0.55, height: 12),
                    SizedBox(height: 8),
                    _ShimmerLine(widthFactor: 0.8, height: 10),
                    SizedBox(height: 8),
                    _ShimmerLine(widthFactor: 0.9, height: 10),
                    SizedBox(height: 8),
                    _ShimmerLine(widthFactor: 0.6, height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth * widthFactor,
          height: height.sp,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(10.sp),
          ),
        );
      },
    );
  }
}
