import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

class GoalCard extends StatefulWidget {
  final String title;
  final String valueText;
  final int percentage;
  final Color barColor;
  final VoidCallback? onEdit;

  const GoalCard({
    super.key,
    required this.title,
    required this.valueText,
    required this.percentage,
    required this.barColor,
    this.onEdit,
  });

  @override
  State<GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<GoalCard> {
  @override
  Widget build(BuildContext context) {
    double progress = widget.percentage / 100.0;
    if (progress > 1.0) {
      progress = 1.0;
    }
    if (progress < 0.0) {
      progress = 0.0;
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13,
                        color: LightTheme.secondaryText,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      widget.valueText,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: LightTheme.primaryText,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: widget.onEdit,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: LightTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress ,
                minHeight: 7,
                backgroundColor: LightTheme.border,
                valueColor: AlwaysStoppedAnimation<Color>(widget.barColor),
              ),
            ),
            SizedBox(height: 8),
            Text(
              '${widget.percentage}%',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                color: LightTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
