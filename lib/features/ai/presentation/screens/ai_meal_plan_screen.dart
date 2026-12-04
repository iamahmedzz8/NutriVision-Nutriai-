
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class PlannedMeal {
  final String slot;
  final String name;
  final String emoji;
  final int minutes;
  final int kcal;
  final int protein;

  const PlannedMeal({
    required this.slot,
    required this.name,
    required this.emoji,
    required this.minutes,
    required this.kcal,
    required this.protein,
  });
}

class AiMealPlanScreen extends StatelessWidget {
  const AiMealPlanScreen({super.key});

  // Localized mock meals.
  List<PlannedMeal> _localizedMeals(
      AppLocalizations l10n,
      ) {
    return [
      PlannedMeal(
        slot: l10n.breakfast,
        name: l10n.proteinOatmeal,
        emoji: '🥣',
        minutes: 10,
        kcal: 420,
        protein: 32,
      ),
      PlannedMeal(
        slot: l10n.lunch,
        name: l10n.grilledChickenBowl,
        emoji: '🍗',
        minutes: 25,
        kcal: 580,
        protein: 55,
      ),
      PlannedMeal(
        slot: l10n.dinner,
        name: l10n.tunaPotatoBowl,
        emoji: '🐟',
        minutes: 15,
        kcal: 460,
        protein: 45,
      ),
      PlannedMeal(
        slot: l10n.snack,
        name: l10n.greekYogurtBerries,
        emoji: '🍎',
        minutes: 5,
        kcal: 180,
        protein: 18,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final meals = _localizedMeals(l10n);

    final totalKcal = meals.fold<int>(
      0,
          (sum, meal) => sum + meal.kcal,
    );

    final totalProtein = meals.fold<int>(
      0,
          (sum, meal) => sum + meal.protein,
    );

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16, 12, 16, 24,
          ),
          children: [
            // Header
            Row(
              children: [
                Tooltip(
                  message: l10n.back,
                  child: InkWell(
                    onTap: () =>
                        Navigator.maybePop(context),
                    borderRadius:
                    BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.lightSurface,
                        borderRadius:
                        BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.lightBorder,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.yourAiMealPlan,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.lightText,
                        ),
                      ),

                      Text(
                        '✦ ${l10n.personalizedForGoal}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.aiPurple,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _SummaryCard(
              kcal: totalKcal,
              protein: totalProtein,
            ),

            const SizedBox(height: 12),

            // Planned meals
            for (final meal in meals) ...[
              _PlannedMealTile(meal: meal),
              const SizedBox(height: 10),
            ],

            const SizedBox(height: 6),

            // Regenerate
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(
                Icons.auto_awesome,
                size: 18,
              ),
              label: Text(
                l10n.regenerateWithAI,
                textAlign: TextAlign.center,
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                backgroundColor: AppColors.aiPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Meal plan actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      backgroundColor:
                      AppColors.lightSurface,
                      foregroundColor:
                      AppColors.lightText,
                      side: const BorderSide(
                        color: AppColors.lightBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.swapMeal,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.addToPlan,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int kcal;
  final int protein;

  const _SummaryCard({
    required this.kcal,
    required this.protein,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.aiPurple.withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            numberFormat.format(kcal),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.lightText,
            ),
          ),

          Text(
            l10n.kcalPerDay,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),

          const Text(
            '·',
            style: TextStyle(
              color: AppColors.secondaryText,
            ),
          ),

          Text(
            l10n.proteinAmount(protein),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlannedMealTile extends StatelessWidget {
  final PlannedMeal meal;

  const _PlannedMealTile({
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              meal.emoji,
              style: const TextStyle(fontSize: 24),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 3,
                  crossAxisAlignment:
                  WrapCrossAlignment.center,
                  children: [
                    Text(
                      meal.slot,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),

                    const Icon(
                      Icons.timer_outlined,
                      size: 11,
                      color: AppColors.secondaryText,
                    ),

                    Text(
                      l10n.minutesShort(meal.minutes),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 3),

                Text(
                  meal.name,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Flexible(
            flex: 2,
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.calorieAmount(meal.kcal),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  l10n.proteinAmount(meal.protein),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
