
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import 'ai_meal_plan_screen.dart';

class RecommendedMeal {
  final String name;
  final String emoji;
  final int minutes;
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;

  const RecommendedMeal({
    required this.name,
    required this.emoji,
    required this.minutes,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}

class AiRecommendationsScreen extends StatefulWidget {
  const AiRecommendationsScreen({super.key});

  @override
  State<AiRecommendationsScreen> createState() =>
      _AiRecommendationsScreenState();
}

class _AiRecommendationsScreenState
    extends State<AiRecommendationsScreen> {
  int _selected = 0;

  // Localized mock meals.
  // Replace with Bloc state when the API is ready.
  List<RecommendedMeal> _localizedMeals(
      AppLocalizations l10n,
      ) {
    return [
      RecommendedMeal(
        name: l10n.lemonHerbChickenBowl,
        emoji: '🍗',
        minutes: 20,
        kcal: 480,
        protein: 52,
        carbs: 38,
        fat: 12,
      ),
      RecommendedMeal(
        name: l10n.tunaPotatoBowl,
        emoji: '🐟',
        minutes: 15,
        kcal: 420,
        protein: 45,
        carbs: 40,
        fat: 8,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final filters = [
      l10n.highProtein,
      l10n.lowCalorie,
      l10n.muscleGain,
    ];

    final meals = _localizedMeals(l10n);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16, 16, 16, 24,
          ),
          children: [
            // Header
            Text(
              l10n.aiRecommendations,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.lightText,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              '✦ ${l10n.aiRecommendationsSubtitle}',
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.aiPurple,
              ),
            ),

            const SizedBox(height: 16),

            // Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0;
                  i < filters.length;
                  i++) ...[
                    _FilterChip(
                      label: filters[i],
                      selected: i == _selected,
                      onTap: () {
                        setState(() {
                          _selected = i;
                        });
                      },
                    ),

                    if (i < filters.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Recommendations
            for (final meal in meals) ...[
              RecommendedMealCard(meal: meal),
              const SizedBox(height: 14),
            ],

            Center(
              child: Text(
                '✦ ${l10n.generatedByNutriAI}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.aiPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.aiPurple
                : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.aiPurple
                  : AppColors.lightBorder,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : AppColors.lightText,
            ),
          ),
        ),
      ),
    );
  }
}

class RecommendedMealCard extends StatelessWidget {
  final RecommendedMeal meal;

  const RecommendedMealCard({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          // Meal information
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.1,
                  ),
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: Text(
                  meal.emoji,
                  style: const TextStyle(fontSize: 26),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightText,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Row(
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 13,
                          color: AppColors.secondaryText,
                        ),

                        const SizedBox(width: 3),

                        Flexible(
                          child: Text(
                            l10n.minutesShort(
                              meal.minutes,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color:
                              AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _MacroRow(meal: meal),

          const SizedBox(height: 12),

          // Meal actions
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: l10n.viewRecipe,
                  background:
                  AppColors.aiPurple.withValues(
                    alpha: 0.12,
                  ),
                  foreground: AppColors.aiPurple,
                  onTap: () {},
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _ActionButton(
                  label: l10n.addToMealPlan,
                  background: AppColors.primary,
                  foreground: Colors.white,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                      const AiMealPlanScreen(),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _ActionButton(
                  label: l10n.swap,
                  background: AppColors.lightBackground,
                  foreground: AppColors.lightText,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  final RecommendedMeal meal;

  const _MacroRow({
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Macro(
            value: numberFormat.format(meal.kcal),
            label: l10n.kcalUnit,
            color: AppColors.accentOrange,
          ),

          _Macro(
            value:
            '${numberFormat.format(meal.protein)} '
                '${l10n.gramUnit}',
            label: l10n.protein,
            color: AppColors.primary,
          ),

          _Macro(
            value:
            '${numberFormat.format(meal.carbs)} '
                '${l10n.gramUnit}',
            label: l10n.carbs,
            color: AppColors.lightText,
          ),

          _Macro(
            value:
            '${numberFormat.format(meal.fat)} '
                '${l10n.gramUnit}',
            label: l10n.fat,
            color: AppColors.lightText,
          ),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _Macro({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),

            const SizedBox(height: 2),

            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 38,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 8,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}
