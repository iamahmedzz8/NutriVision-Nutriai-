
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/features/auth/widgets/auth_back_button.dart';
import 'package:nutrivision/features/home/presentation/screens/main_navigation_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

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
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthBackButton(),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.bodyInformation,
                          style: textTheme.headlineMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          l10n.stepOf(2, 5),
                          style: textTheme.bodyMedium
                              ?.copyWith(
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Progress indicator
              const StepIndicator(
                currentStep: 2,
              ),

              const SizedBox(height: 16),

              // Description
              Text(
                l10n.bodyInformationSubtitle,
                textAlign: TextAlign.start,
                style: textTheme.bodyMedium,
              ),

              const SizedBox(height: 16),

              // Height
              BodyMetricCard(
                label: l10n.height,
                value: '178',
                unit: l10n.centimeters,
              ),

              const SizedBox(height: 12),

              // Weight
              BodyMetricCard(
                label: l10n.weight,
                value: '78',
                unit: l10n.kilograms,
              ),

              const SizedBox(height: 12),

              // Gender
              const GenderSelector(),

              const SizedBox(height: 16),

              // Continue
              ElevatedButton(
                onPressed: () => _continue(context),
                child: Text(l10n.continueLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
