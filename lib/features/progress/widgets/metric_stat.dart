import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

class MetricStatCard extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color progressColor;

  const MetricStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.progress,
    required this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    double safeProgress = progress;
    if (safeProgress > 1.0) {
      safeProgress = 1.0;
    }
    if (safeProgress < 0.0) {
      safeProgress = 0.0;
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                color: LightTheme.secondaryText,
              ),
            ),
            SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: LightTheme.primaryText,
              ),
            ),
            SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: safeProgress,
                minHeight: 6,
                backgroundColor: LightTheme.border,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}