
import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/features/auth/presentation/screens/login_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import 'onboarding_page.dart';

Future<void> _finishOnboarding(BuildContext context) async {
  await PrefsService.setOnboardingCompleted(true);

  if (!context.mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => LoginScreen(),
    ),
        (route) => false,
  );
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return OnboardingPage(
      index: 0,
      emoji: '🥗',
      cardColor: context.nutriPrimary.withValues(
        alpha: 0.1,
      ),
      title: l10n.onboardingNutritionTitle,
      subtitle: l10n.onboardingNutritionSubtitle,
      buttonText: l10n.next,
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const OnboardingAiScreen(),
        ),
      ),
      onSkip: () => _finishOnboarding(context),
    );
  }
}

class OnboardingAiScreen extends StatelessWidget {
  const OnboardingAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return OnboardingPage(
      index: 1,
      emoji: '✨',
      cardColor: AppColors.aiPurple.withValues(
        alpha: 0.12,
      ),
      title: l10n.onboardingAiTitle,
      subtitle: l10n.onboardingAiSubtitle,
      buttonText: l10n.next,
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const OnboardingGoalsScreen(),
        ),
      ),
      onSkip: () => _finishOnboarding(context),
    );
  }
}

class OnboardingGoalsScreen extends StatelessWidget {
  const OnboardingGoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return OnboardingPage(
      index: 2,
      emoji: '🎯',
      cardColor: context.nutriPrimary.withValues(
        alpha: 0.1,
      ),
      title: l10n.onboardingGoalsTitle,
      subtitle: l10n.onboardingGoalsSubtitle,
      buttonText: l10n.getStarted,
      onPressed: () => _finishOnboarding(context),
      onSkip: () => _finishOnboarding(context),
    );
  }
}
