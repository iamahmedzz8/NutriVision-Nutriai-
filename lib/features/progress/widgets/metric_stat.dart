import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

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
    final safeProgress = progress.isFinite
        ? progress.clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                color: context.nutriTextSecondary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              value,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: context.nutriTextPrimary,
              ),
            ),

            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: safeProgress,
                minHeight: 6,
                backgroundColor: context.nutriBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progressColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}