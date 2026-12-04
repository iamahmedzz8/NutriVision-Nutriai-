import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import '../../widgets/onboarding_indicator.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.emoji,
    required this.cardColor,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onPressed,
    required this.onSkip,
  });

  final int index;
  final String emoji;
  final Color cardColor;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onPressed;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            24, 12, 24, 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize:
                    MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.skip,
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              AspectRatio(
                aspectRatio: 1.8,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 64),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              OnboardingIndicator(
                currentIndex: index,
              ),

              const SizedBox(height: 16),

              Text(
                title,
                textAlign: TextAlign.start,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                subtitle,
                textAlign: TextAlign.start,
                style: textTheme.bodyMedium,
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: onPressed,
                child: Text(buttonText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
