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
    const minSegmentWidth = 10.0;
    const gapWidth = 3.0;
    const availableWidth = totalBarWidth - (gapWidth * 2);

    final totalMacros = proteinGrams + carbsGrams + fatGrams;
    late final double proteinWidth;
    late final double carbsWidth;
    late final double fatWidth;

    if (totalMacros <= 0) {
      proteinWidth = availableWidth / 3;
      carbsWidth = availableWidth / 3;
      fatWidth = availableWidth / 3;
    } else {
      final rawProtein = (proteinGrams / totalMacros) * availableWidth;
      final rawCarbs = (carbsGrams / totalMacros) * availableWidth;
      final rawFat = (fatGrams / totalMacros) * availableWidth;

      final p = rawProtein < minSegmentWidth ? minSegmentWidth : rawProtein;
      final c = rawCarbs < minSegmentWidth ? minSegmentWidth : rawCarbs;
      final f = rawFat < minSegmentWidth ? minSegmentWidth : rawFat;
      final scale = availableWidth / (p + c + f);

      proteinWidth = p * scale;
      carbsWidth = c * scale;
      fatWidth = f * scale;
    }

    return SizedBox(
      width: totalBarWidth,
      height: 10,
      child: Row(
        children: [
          _BarSegment(width: proteinWidth, color: context.nutriPrimary),
          const SizedBox(width: gapWidth),
          _BarSegment(width: carbsWidth, color: AppColors.accentOrange),
          const SizedBox(width: gapWidth),
          _BarSegment(width: fatWidth, color: AppColors.hydrationBlue),
        ],
      ),
    );
  }
}

class _BarSegment extends StatelessWidget {
  final double width;
  final Color color;

  const _BarSegment({required this.width, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
