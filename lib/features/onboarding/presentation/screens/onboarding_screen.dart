import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/features/auth/presentation/screens/login_screen.dart';

import 'onboarding_page.dart';

Future<void> _finishOnboarding(BuildContext context) async {
  await PrefsService.setOnboardingCompleted(true);

  if (!context.mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => LoginScreen()),
    (route) => false,
  );
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      index: 0,
      emoji: '🥗',
      cardColor: AppColors.primary.withValues(alpha: 0.1),
      title: 'Understand Your Nutrition',
      subtitle: 'Track calories, macros, and meals effortlessly.',
      buttonText: 'Next',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingAiScreen()),
      ),
      onSkip: () => _finishOnboarding(context),
    );
  }
}

class OnboardingAiScreen extends StatelessWidget {
  const OnboardingAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      index: 1,
      emoji: '✨',
      cardColor: AppColors.aiPurple.withValues(alpha: 0.12),
      title: 'Let AI Guide You',
      subtitle: 'Get personalized nutrition recommendations powered by AI.',
      buttonText: 'Next',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingGoalsScreen()),
      ),
      onSkip: () => _finishOnboarding(context),
    );
  }
}

class OnboardingGoalsScreen extends StatelessWidget {
  const OnboardingGoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      index: 2,
      emoji: '🎯',
      cardColor: AppColors.primary.withValues(alpha: 0.1),
      title: 'Reach Your Goals',
      subtitle: 'Track your progress and build healthier habits.',
      buttonText: 'Get Started',
      onPressed: () => _finishOnboarding(context),
      onSkip: () => _finishOnboarding(context),
    );
  }
}
