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
    double maxVal = 1;
    for (int i = 0; i < values.length; i++) {
      if (values[i] > maxVal) {
        maxVal = values[i];
      }
    }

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
              averageText,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: LightTheme.primaryText,
              ),
            ),
            SizedBox(height: 18),
            SizedBox(
              height: 105,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(values.length, (index) {
                  double ratio = values[index] / maxVal;
                  if (ratio > 1.0) {
                    ratio = 1.0;
                  }
                  if (ratio < 0.25) {
                    ratio = 0.25;
                  }

                  double barHeight = 76 * ratio;
                  bool isHighlighted = index == highlightIndex;
                  String label = index < dayLabels.length ? dayLabels[index] : '';

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 24,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: isHighlighted
                                ? LightTheme.accentOrange
                                : LightTheme.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11,
                            color: LightTheme.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}