import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/features/auth/widgets/auth_back_button.dart';
import 'package:nutrivision/features/home/presentation/screens/main_navigation_screen.dart';

import '../widgets/body_metric_card.dart';
import '../widgets/gender_selector.dart';
import '../widgets/step_indicator.dart';

class PersonalizationScreen extends StatelessWidget {
  const PersonalizationScreen({super.key});

  Future<void> _continue(BuildContext context) async {
    await PrefsService.setPersonalizationCompleted(true);

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AuthBackButton(),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Body Information',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'STEP 2 OF 5',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const StepIndicator(currentStep: 2),
              const SizedBox(height: 16),

              Text(
                'Tell us about your body so NutriAI can personalize your plan.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),

              const BodyMetricCard(label: 'Height', value: '178', unit: 'cm'),
              const SizedBox(height: 12),

              const BodyMetricCard(label: 'Weight', value: '78', unit: 'kg'),
              const SizedBox(height: 12),

              const GenderSelector(),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () => _continue(context),
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
