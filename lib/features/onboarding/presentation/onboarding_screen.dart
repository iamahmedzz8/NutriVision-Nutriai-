import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'onboarding_page.dart';

// Screen 1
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
    );
  }
}

// Screen 2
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
    );
  }
}

// Screen 3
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
      onPressed: () {}, // no next screen yet
    );
  }
}