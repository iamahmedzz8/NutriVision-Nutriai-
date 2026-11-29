import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

import '../../../../core/widgets/app_card.dart';
import '../../../meal_tracking/models/meal.dart';

Color _track(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : const Color(0xFFEDEADF);

Color _muted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSecondaryText
        : AppColors.secondaryText;

class LangToggle extends StatelessWidget {
  final bool arabic;
  final ValueChanged<bool> onChanged;

  const LangToggle({
    super.key,
    required this.arabic,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageButton(
            title: 'EN',
            selected: !arabic,
            onTap: () => onChanged(false),
          ),
          _LanguageButton(
            title: 'AR',
            selected: arabic,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : _muted(context),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class CaloriesCard extends StatelessWidget {
  final int kcal;
  final int goal;

  const CaloriesCard({
    super.key,
    required this.kcal,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (kcal / goal).clamp(0.0, 1.0);
    final muted = _muted(context);
    final remaining = (goal - kcal).clamp(0, goal);

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: CustomPaint(
              painter: _RingPainter(
                progress: progress,
                color: AppColors.primary,
                trackColor: _track(context),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatNumber(kcal),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '/ ${_formatNumber(goal)} kcal',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Calories', style: TextStyle(fontSize: 14, color: muted)),
                const SizedBox(height: 6),
                Text(
                  '$remaining kcal remaining',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentOrange,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  kcal <= goal ? 'On track for your goal' : 'Goal exceeded',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatNumber(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 13.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    paint.color = trackColor;
    canvas.drawCircle(center, radius, paint);

    paint.color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
          old.color != color ||
          old.trackColor != trackColor;
}

class MacroCard extends StatelessWidget {
  final String label;
  final double value;
  final double goal;
  final Color color;

  const MacroCard({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / goal).clamp(0.0, 1.0);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: _muted(context))),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${value.toStringAsFixed(0)} / ${goal.toStringAsFixed(0)}g',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: _track(context),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class MealTile extends StatelessWidget {
  final Meal meal;

  const MealTile({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final muted = _muted(context);

    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(meal.icon, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.type, style: TextStyle(fontSize: 12.5, color: muted)),
                const SizedBox(height: 2),
                Text(
                  meal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(meal.time, style: TextStyle(fontSize: 12.5, color: muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${meal.kcal} kcal',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${meal.protein.toStringAsFixed(0)}g protein',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WaterBar extends StatelessWidget {
  final double water;
  final double goal;
  final VoidCallback onTap;

  const WaterBar({
    super.key,
    required this.water,
    required this.goal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.hydrationBlue
              .withValues(alpha: isDark ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Text('💧', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Water intake',
                style: TextStyle(
                  color: AppColors.hydrationBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            Text(
              '${water.toStringAsFixed(1)}L / ${goal.toStringAsFixed(1)}L',
              style: const TextStyle(
                color: AppColors.hydrationBlue,
                fontWeight: FontWeight.w800,
                fontSize: 14.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}