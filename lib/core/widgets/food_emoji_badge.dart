import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class FoodEmojiBadge extends StatelessWidget {
  final String emoji;
  final double size;
  final double borderRadius;
  final double emojiSize;

  const FoodEmojiBadge({
    super.key,
    required this.emoji,
    this.size = 56,
    this.borderRadius = 15.68,
    this.emojiSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.nutriIconTint,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: emojiSize, height: 1.1)),
    );
  }
}
