
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/services/prefs_service.dart';

import 'package:nutrivision/features/auth/presentation/screens/login_screen.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/features/language/presentation/screens/language.dart';
import 'package:nutrivision/features/onboarding/presentation/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future<void>.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    final auth = sl<FirebaseAuth>();
    final user = auth.currentUser;

    final Widget nextScreen;

    if (user != null) {
      // PersonalizationScreen checks the current
      // account's profile in Firestore.
      nextScreen = const PersonalizationScreen();
    } else if (PrefsService.isOnboardingCompleted) {
      nextScreen = const LoginScreen();
    } else if (PrefsService.isLanguageSelected) {
      nextScreen = const OnboardingScreen();
    } else {
      nextScreen = const LanguageScreen();
    }

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => nextScreen,
      ),
          (route) => false,
    );
  }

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
                color: AppColors.white.withValues(
                  alpha: 0.85,
                ),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
