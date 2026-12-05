
import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class MacroBreakdownBar extends StatelessWidget {
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

  const MacroBreakdownBar({
    super.key,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  @override
  Widget build(BuildContext context) {
    const totalBarWidth = 190.0;
    const barHeight = 10.0;
    const gapWidth = 3.0;

    final segments = <({int grams, Color color})>[
      (
      grams: proteinGrams,
      color: context.nutriPrimary,
      ),
      (
      grams: carbsGrams,
      color: AppColors.accentOrange,
      ),
      (
      grams: fatGrams,
      color: AppColors.hydrationBlue,
      ),
    ].where(
          (segment) => segment.grams > 0,
    ).toList();

    // No macronutrients: display a neutral bar.
    if (segments.isEmpty) {
      return Container(
        width: totalBarWidth,
        height: barHeight,
        decoration: BoxDecoration(
          color: context.nutriBorder,
          borderRadius: BorderRadius.circular(999),
        ),
      );
    }

    return SizedBox(
      width: totalBarWidth,
      height: barHeight,
      child: Row(
        children: [
          for (int i = 0; i < segments.length; i++) ...[
            if (i > 0)
              const SizedBox(width: gapWidth),

            Expanded(
              flex: segments[i].grams,
              child: _BarSegment(
                color: segments[i].color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarSegment extends StatelessWidget {
  final Color color;

  const _BarSegment({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
