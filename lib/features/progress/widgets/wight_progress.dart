
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class WeightProgressCard extends StatelessWidget {
  final String title;
  final String summaryText;
  final List<double> weights;

  const WeightProgressCard({
    super.key,
    required this.title,
    required this.summaryText,
    required this.weights,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                color: context.nutriTextSecondary,
              ),
            ),

            const SizedBox(height: 6),

            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                summaryText,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: context.nutriTextPrimary,
                ),
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              height: 95,
              width: double.infinity,
              child: CustomPaint(
                painter: WeightLinePainter(
                  weights: weights,
                  color: context.nutriPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeightLinePainter extends CustomPainter {
  final List<double> weights;
  final Color color;

  WeightLinePainter({
    required List<double> weights,
    required this.color,
  }) : weights = List<double>.unmodifiable(weights);

  @override
  void paint(Canvas canvas, Size size) {
    if (weights.isEmpty ||
        size.width <= 12 ||
        size.height <= 24 ||
        weights.any((value) => !value.isFinite)) {
      return;
    }

    const double horizontalPad = 6;
    const double topPad = 10;
    const double bottomPad = 14;

    final chartWidth =
        size.width - horizontalPad * 2;

    final chartHeight =
        size.height - topPad - bottomPad;

    double minVal = weights.first;
    double maxVal = weights.first;

    for (final weight in weights) {
      if (weight < minVal) {
        minVal = weight;
      }

      if (weight > maxVal) {
        maxVal = weight;
      }
    }

    final range = maxVal - minVal;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Single data point.
    if (weights.length == 1) {
      canvas.drawCircle(
        Offset(
          size.width / 2,
          topPad + chartHeight / 2,
        ),
        5,
        dotPaint,
      );

      return;
    }

    final stepX = chartWidth / (weights.length - 1);

    final points = <Offset>[];

    for (int i = 0; i < weights.length; i++) {
      final x = horizontalPad + i * stepX;

      final normalized = range == 0
          ? 0.5
          : (maxVal - weights[i]) / range;

      final y = topPad + normalized * chartHeight;

      points.add(Offset(x, y));
    }

    final linePath = Path()
      ..moveTo(
        points.first.dx,
        points.first.dy,
      );

    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];

      final midX = (current.dx + next.dx) / 2;

      linePath.cubicTo(
        midX,
        current.dy,
        midX,
        next.dy,
        next.dx,
        next.dy,
      );
    }

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, linePaint);

    canvas.drawCircle(
      points.last,
      5,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(
      covariant WeightLinePainter oldDelegate,
      ) {
    return !listEquals(
      oldDelegate.weights,
      weights,
    ) || oldDelegate.color != color;
  }
}
