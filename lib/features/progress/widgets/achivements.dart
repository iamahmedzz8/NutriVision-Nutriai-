import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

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
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.nutriBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 15),
          ),

          const SizedBox(width: 8),

          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.nutriTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}