import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

class AchievementBadge extends StatelessWidget {
  final String emoji;
  final String title;

  const AchievementBadge({
    super.key,
    required this.emoji,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: LightTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LightTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: 15),
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: LightTheme.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}