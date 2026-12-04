
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class NoMealsState extends StatelessWidget {
  final VoidCallback onAddMeal;

  const NoMealsState({
    super.key,
    required this.onAddMeal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.nutriIconTint,
                borderRadius:
                BorderRadius.circular(24),
              ),
              child: const Text(
                '🍽️',
                style: TextStyle(
                  fontSize: 42,
                ),
              ),
            ),

            const SizedBox(height: 17),

            Text(
              l10n.noMeals,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.nutriTextPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 13),

            Text(
              l10n.logFirstMeal,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.nutriTextSecondary,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 13),

            ElevatedButton(
              onPressed: onAddMeal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(108, 45),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(13),
                ),
              ),
              child: Text(
                l10n.addMeal,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
