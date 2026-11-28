import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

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
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                color: LightTheme.secondaryText,
              ),
            ),
            SizedBox(height: 6),
            Text(
              summaryText,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: LightTheme.primaryText,
              ),
            ),
            SizedBox(height: 18),
            SizedBox(
              height: 95,
              width: double.infinity,
              child: CustomPaint(
                painter: WeightLinePainter(weights: weights),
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

  WeightLinePainter({required this.weights});

  @override
  void paint(Canvas canvas, Size size) {
    if (weights.length < 2) {
      return;
    }

    double minVal = weights[0];
    double maxVal = weights[0];

    for (int i = 0; i < weights.length; i++) {
      if (weights[i] < minVal) {
        minVal = weights[i];
      }
      if (weights[i] > maxVal) {
        maxVal = weights[i];
      }
    }

    double range = maxVal - minVal;
    if (range == 0) {
      range = 1;
    }

    double topPad = 10;
    double bottomPad = 14;
    double chartHeight = size.height - topPad - bottomPad;
    double stepX = size.width / (weights.length - 1);

    List<Offset> points = [];
    for (int i = 0; i < weights.length; i++) {
      double x = i * stepX;
      double normalized = (maxVal - weights[i]) / range;
      double y = topPad + (normalized * chartHeight);
      points.add(Offset(x, y));
    }

    Path linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      Offset current = points[i];
      Offset next = points[i + 1];
      double midX = (current.dx + next.dx) / 2;
      linePath.cubicTo(
        midX,
        current.dy,
        midX,
        next.dy,
        next.dx,
        next.dy,
      );
    }

    Paint linePaint = Paint();
    linePaint.color = LightTheme.primary;
    linePaint.style = PaintingStyle.stroke;
    linePaint.strokeWidth = 2.5;
    linePaint.strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, linePaint);

    Offset lastPoint = points[points.length - 1];

    Paint dotPaint = Paint();
    dotPaint.color = LightTheme.primary;
    dotPaint.style = PaintingStyle.fill;

    canvas.drawCircle(lastPoint, 5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant WeightLinePainter oldDelegate) {
    return true;
  }
}