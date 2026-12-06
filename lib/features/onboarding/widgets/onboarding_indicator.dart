import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final isActive = index == currentIndex;
        return Container(
          margin: const EdgeInsets.only(right: 4),
          width: isActive ? 22 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? context.nutriPrimary : context.nutriBorder,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
