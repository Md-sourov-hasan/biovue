import 'package:biovue/features/User/presentation/goals/presentation/habit/widgets/chart_axis_label_helper.dart';
import 'package:flutter/material.dart';

class HabitProgressChartCard extends StatelessWidget {
  const HabitProgressChartCard({
    super.key,
    required this.points,
    required this.labels,
    required this.title,
    required this.subtitle,
    required this.legend,
    required this.maxY,
  });

  final List<double> points;
  final List<String> labels;
  final String title;
  final String subtitle;
  final String legend;
  final double maxY;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 290,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC7D9FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 25 / 2,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2C3E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF8A95A5),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: CustomPaint(
              painter: _HabitChartPainter(
                points: points,
                labels: labels,
                maxY: maxY,
                legend: legend,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitChartPainter extends CustomPainter {
  const _HabitChartPainter({
    required this.points,
    required this.labels,
    required this.maxY,
    required this.legend,
  });
  final List<double> points;
  final List<String> labels;
  final double maxY;
  final String legend;

  @override
  void paint(Canvas canvas, Size size) {
    if (maxY <= 0) return;

    final safePoints = points.isEmpty ? const [0.0] : points;
    final safeLabels = normalizeChartLabels(labels, safePoints.length);

    const topPadding = 10.0;
    const bottomPadding = 38.0;
    const leftPadding = 36.0;
    const rightPadding = 12.0;

    final chartRect = Rect.fromLTWH(
      leftPadding,
      topPadding,
      size.width - leftPadding - rightPadding,
      size.height - topPadding - bottomPadding,
    );

    final gridPaint = Paint()
      ..color = const Color(0xFFE3E8EF)
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final y = chartRect.top + (chartRect.height / 4) * i;
      canvas.drawLine(
          Offset(chartRect.left, y), Offset(chartRect.right, y), gridPaint);

      final labelValue = ((maxY / 4) * (4 - i)).round();
      final labelPainter = TextPainter(
        text: TextSpan(
          text: '$labelValue',
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(
        canvas,
        Offset(
          chartRect.left - labelPainter.width - 6,
          y - (labelPainter.height / 2),
        ),
      );
    }

    final divisionCount = safeLabels.length > 1 ? safeLabels.length - 1 : 1;
    for (int i = 0; i < safeLabels.length; i++) {
      final x = chartRect.left + (chartRect.width / divisionCount) * i;
      canvas.drawLine(
          Offset(x, chartRect.top), Offset(x, chartRect.bottom), gridPaint);
    }

    final path = Path();
    final fillPath = Path();

    final stepX = safePoints.length > 1 ? chartRect.width / (safePoints.length - 1) : 0.0;
    for (int i = 0; i < safePoints.length; i++) {
      final x = chartRect.left + (stepX * i);
      final normalized = (safePoints[i] / maxY).clamp(0.0, 1.0);
      final y = chartRect.bottom - (chartRect.height * normalized);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, chartRect.bottom);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
      if (i == safePoints.length - 1) {
        fillPath.lineTo(x, chartRect.bottom);
        fillPath.close();
      }
    }

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x6637CFA6),
          Color(0x1137CFA6),
        ],
      ).createShader(chartRect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);

    final axisPaint = Paint()
      ..color = const Color(0xFF9AA1AB)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(chartRect.left, chartRect.bottom),
      Offset(chartRect.right, chartRect.bottom),
      axisPaint,
    );

    final textStyle = const TextStyle(color: Color(0xFF6B7280), fontSize: 12);

    for (int i = 0; i < safeLabels.length; i++) {
      final x = chartRect.left + (chartRect.width / divisionCount) * i;
      final painter = TextPainter(
        text: TextSpan(
          text: compactAxisLabel(index: i, labels: safeLabels),
          style: textStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
          canvas, Offset(x - painter.width / 2, chartRect.bottom + 6));
    }

    final legendSquare = Paint()..color = const Color(0xFFB7E2BB);
    final legendX = chartRect.right - 70;
    final legendY = chartRect.bottom + 24;
    canvas.drawRect(
      Rect.fromLTWH(legendX, legendY, 10, 10),
      legendSquare,
    );
    final legendPainter = TextPainter(
      text: TextSpan(
        text: legend,
        style: const TextStyle(
          color: Color(0xFF4B5563),
          fontSize: 10,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    legendPainter.paint(canvas, Offset(legendX + 14, legendY - 1));
  }

  @override
  bool shouldRepaint(covariant _HabitChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.labels != labels ||
        oldDelegate.maxY != maxY ||
        oldDelegate.legend != legend;
  }
}
