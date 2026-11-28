import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

class MealTimelineItem extends StatelessWidget {
  final String time;
  final String mealType;
  final String mealTitle;
  final String calories;
  final String protein;
  final Widget leadingIcon;
  final bool showLine;
  final VoidCallback? onTap;

  const MealTimelineItem({
    super.key,
    required this.time,
    required this.mealType,
    required this.mealTitle,
    required this.calories,
    required this.protein,
    required this.leadingIcon,
    this.showLine = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 46,
            child: Column(
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    color: LightTheme.secondaryText,
                  ),
                ),
                SizedBox(height: 6),
                if (showLine)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: LightTheme.border,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: LightTheme.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: LightTheme.border),
                          ),
                          alignment: Alignment.center,
                          child: leadingIcon,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                mealType,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 14,
                                  color: LightTheme.secondaryText,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                mealTitle,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: LightTheme.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              calories,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: LightTheme.primaryText,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              protein,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: LightTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}