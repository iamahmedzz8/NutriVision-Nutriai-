import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class NutriAiPlanningState extends StatelessWidget {
  const NutriAiPlanningState({super.key});

  @override
  Widget build(BuildContext context) {
    final skeleton = context.isDarkMode
        ? AppColors.darkBorder
        : const Color(0xFFEDE9E1);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
      children: [
        Text(
          'NutriAI',
          style: TextStyle(
            color: context.nutriTextPrimary,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          '✦ NutriAI is thinking...',
          style: TextStyle(
            color: AppColors.aiPurple,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Creating your personalized meal plan...',
          style: TextStyle(color: context.nutriTextSecondary, fontSize: 13),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < 3; i++) ...[
          Container(
            height: 72,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: context.nutriSurface,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(
              children: [
                Container(
                  width: 51,
                  height: 51,
                  decoration: BoxDecoration(
                    color: skeleton,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 146,
                        height: 11,
                        decoration: BoxDecoration(
                          color: skeleton,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 92,
                        height: 10,
                        decoration: BoxDecoration(
                          color: skeleton,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
        ],
      ],
    );
  }
}
