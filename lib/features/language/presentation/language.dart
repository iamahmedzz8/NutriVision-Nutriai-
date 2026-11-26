import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/features/language/widgets/language_options.dart';
import 'package:nutrivision/features/language/widgets/language_toggle.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selected = 'EN';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'N',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Choose Your Language',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You can change it anytime in Settings.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              LanguageOption(
                code: 'EN',
                name: 'English',
                isSelected: _selected == 'EN',
                onTap: () => setState(() => _selected = 'EN'),
              ),
              const SizedBox(height: 14),
              LanguageOption(
                code: 'ع',
                name: 'العربية',
                isSelected: _selected == 'AR',
                onTap: () => setState(() => _selected = 'AR'),
              ),
              const SizedBox(height: 20),

              LanguageToggle(isEnglish: _selected == 'EN'),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Continue',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}