import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';


class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                'N',
                style: textTheme.headlineLarge?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nutriai',
              style: textTheme.headlineMedium?.copyWith(
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Smart Nutrition. Powered by AI.',
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}