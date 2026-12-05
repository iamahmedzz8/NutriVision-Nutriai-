import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../meal_tracking/models/meal.dart';

bool _isArabic(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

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

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ??
              theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder
                : AppColors.lightBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageButton(
              title: 'EN',
              selected: !arabic,
              onTap: () {
                if (arabic) onChanged(false);
              },
            ),
            _LanguageButton(
              title: 'AR',
              selected: arabic,
              onTap: () {
                if (!arabic) onChanged(true);
              },
            ),
          ],
        ),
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
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : _muted(context),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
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
    final l10n = AppLocalizations.of(context);
    final arabic = _isArabic(context);

    final progress = goal > 0
        ? (kcal / goal).clamp(0.0, 1.0)
        : 0.0;

    final muted = _muted(context);
    final remaining = math.max(0, goal - kcal);

    final unit = arabic ? 'سعرة' : 'kcal';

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
                      '/ ${_formatNumber(goal)} $unit',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.calories,
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  arabic
                      ? 'متبقي $remaining سعرة حرارية'
                      : '$remaining kcal remaining',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentOrange,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  kcal <= goal
                      ? (arabic
                      ? 'أنت على المسار الصحيح'
                      : 'On track for your goal')
                      : (arabic
                      ? 'تجاوزت هدفك اليومي'
                      : 'Goal exceeded'),
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                  ),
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
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(',');
      }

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

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    paint.color = trackColor;

    canvas.drawCircle(center, radius, paint);

    paint.color = color;

    canvas.drawArc(
      Rect.fromCircle(
        center: center,
        radius: radius,
      ),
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

// Macronutrients Card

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
    final arabic = _isArabic(context);

    final progress = goal > 0
        ? (value / goal).clamp(0.0, 1.0)
        : 0.0;

    final unit = arabic ? 'جم' : 'g';

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        12, 14, 12, 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: _muted(context),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '${value.toStringAsFixed(0)} / '
                  '${goal.toStringAsFixed(0)} $unit',
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: _track(context),
              valueColor:
              AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}


class MealTile extends StatelessWidget {
  final Meal meal;
  final VoidCallback? onTap;

  const MealTile({
    super.key,
    required this.meal,
    this.onTap,
  });
  String _localizedMealType(
      BuildContext context,
      String type,
      ) {
    final l10n = AppLocalizations.of(context);

    return switch (type.trim().toLowerCase()) {
      'breakfast' => l10n.breakfast,
      'lunch' => l10n.lunch,
      'dinner' => l10n.dinner,
      'snack' || 'snacks' => l10n.snacks,
      _ => type,
    };
  }

  String _localizedMealName(BuildContext context) {
    if (!_isArabic(context)) return meal.name;

    return switch (meal.name.trim().toLowerCase()) {
      'protein oatmeal' => 'شوفان غني بالبروتين',
      'grilled chicken bowl' => 'طبق دجاج مشوي',
      'tuna potato bowl' => 'طبق تونة وبطاطس',
      _ => meal.name,
    };
  }

  @override
  Widget build(BuildContext context) {
    final muted = _muted(context);
    final arabic = _isArabic(context);
    final l10n = AppLocalizations.of(context);

    final calorieUnit = arabic ? 'سعرة' : 'kcal';
    final gramUnit = arabic ? 'جم' : 'g';

    return GestureDetector(
        onTap: onTap,
        child: AppCard(
          padding: const EdgeInsets.all(10),
          child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(
                alpha: 0.10,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              meal.icon,
              style: const TextStyle(fontSize: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  _localizedMealType(context, meal.type),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _localizedMealName(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meal.time,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: 8,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.end,
              children: [
                Text(
                  '${meal.kcal} $calorieUnit',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${meal.protein.toStringAsFixed(0)} '
                      '$gramUnit ${l10n.protein}',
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
    ));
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
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final arabic = _isArabic(context);
    final unit = arabic ? 'لتر' : 'L';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.hydrationBlue.withValues(
            alpha: isDark ? 0.18 : 0.12,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Text(
              '💧',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                arabic ? 'شرب المياه' : 'Water intake',
                style: const TextStyle(
                  color: AppColors.hydrationBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${water.toStringAsFixed(1)} $unit / '
                  '${goal.toStringAsFixed(1)} $unit',
              textDirection: TextDirection.ltr,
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
