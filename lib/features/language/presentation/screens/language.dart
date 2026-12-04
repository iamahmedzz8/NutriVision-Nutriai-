
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/localization/locale_cubit.dart';
import 'package:nutrivision/features/language/widgets/language_options.dart';
import 'package:nutrivision/features/language/widgets/language_toggle.dart';
import 'package:nutrivision/features/onboarding/presentation/screens/onboarding_screen.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() =>
      _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selected = 'EN';
  bool _isSaving = false;

  bool get _isArabic => _selected == 'AR';

  @override
  void initState() {
    super.initState();

    _selected = context
        .read<LocaleCubit>()
        .state
        .languageCode
        .toUpperCase();
  }

  Future<void> _continue() async {
    if (_isSaving) return;

    final localeCubit = context.read<LocaleCubit>();

    setState(() => _isSaving = true);

    try {
      await localeCubit.changeLanguage(
        _selected.toLowerCase(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const OnboardingScreen(),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isArabic
                ? 'تعذر حفظ اللغة. يرجى المحاولة مرة أخرى.'
                : 'Unable to save your language. Please try again.',
          ),
        ),
      );

      setState(() => _isSaving = false);
    }
  }

  void _selectLanguage(String languageCode) {
    if (_isSaving) return;

    setState(() {
      _selected = languageCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Directionality(
      textDirection: _isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                  child: Text(
                    'N',
                    style:
                    textTheme.titleLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  _isArabic
                      ? 'اختر لغتك'
                      : 'Choose Your Language',
                  style:
                  textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _isArabic
                      ? 'يمكنك تغيير اللغة في أي وقت من الإعدادات.'
                      : 'You can change it anytime in Settings.',
                  style: textTheme.bodyMedium,
                ),

                const SizedBox(height: 24),

                LanguageOption(
                  code: 'EN',
                  name: 'English',
                  isSelected: _selected == 'EN',
                  onTap: () => _selectLanguage('EN'),
                ),

                const SizedBox(height: 14),

                LanguageOption(
                  code: 'ع',
                  name: 'العربية',
                  isSelected: _selected == 'AR',
                  onTap: () => _selectLanguage('AR'),
                ),

                const SizedBox(height: 20),

                LanguageToggle(
                  isEnglish: _selected == 'EN',
                ),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed:
                    _isSaving ? null : _continue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child:
                      CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                        : Text(
                      _isArabic
                          ? 'متابعة'
                          : 'Continue',
                      style: textTheme.labelLarge
                          ?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
