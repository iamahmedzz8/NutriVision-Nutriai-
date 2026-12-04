
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

class CaloriesBarCard extends StatelessWidget {
  final String title;
  final String averageText;
  final List<String> dayLabels;
  final List<double> values;
  final int highlightIndex;

  const CaloriesBarCard({
    super.key,
    required this.title,
    required this.averageText,
    required this.dayLabels,
    required this.values,
    required this.highlightIndex,
  });

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);

    final safeValues = values.map((value) {
      if (!value.isFinite || value < 0) {
        return 0.0;
      }

      return value;
    }).toList();

    double maxVal = 1.0;

    for (final value in safeValues) {
      if (value > maxVal) {
        maxVal = value;
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart title
            Text(
              title,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                color: LightTheme.secondaryText,
              ),
            ),

            const SizedBox(height: 6),

            // Average calories
            Text(
              averageText,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: LightTheme.primaryText,
              ),
            ),

            const SizedBox(height: 18),

            // Calories chart
            if (safeValues.isNotEmpty)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(
                    safeValues.length,
                        (index) {
                      final ratio =
                      (safeValues[index] / maxVal)
                          .clamp(0.0, 1.0)
                          .toDouble();

                      final barHeight = 76 * ratio;

                      final isHighlighted =
                          index == highlightIndex;

                      final label = index < dayLabels.length
                          ? dayLabels[index]
                          : '';

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 76,
                                child: Align(
                                  alignment:
                                  Alignment.bottomCenter,
                                  child: Container(
                                    width: 24,
                                    height: barHeight,
                                    decoration: BoxDecoration(
                                      color: isHighlighted
                                          ? LightTheme
                                          .accentOrange
                                          : LightTheme
                                          .background,
                                      borderRadius:
                                      BorderRadius.circular(
                                        8,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                label,
                                textDirection: textDirection,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 11,
                                  color:
                                  LightTheme.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
