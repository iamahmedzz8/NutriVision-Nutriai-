
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_cubit.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/recommendations/domain/entities/recipe_entity.dart';
import 'package:nutrivision/features/recommendations/presentation/localization/recipe_localization.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

const List<String> _kGoalPrompts = [
  'Healthy high-protein meal ideas',
  'Healthy low-calorie meal ideas (300 to 400 kcal each)',
  'Muscle gain meal ideas: high protein with enough calories to build muscle',
];

const String _kRecommendationsPrompt = 'Healthy high-protein meal ideas';

class RecommendedMeal {
  final String name;
  final String emoji;
  final int minutes;
  final int kcal;
  final int protein;

  final int? carbs;
  final int? fat;

  const RecommendedMeal({
    required this.name,
    required this.emoji,
    required this.minutes,
    required this.kcal,
    required this.protein,
    this.carbs,
    this.fat,
  });
}

class AiRecommendationsScreen extends StatelessWidget {
  const AiRecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NutriAiCubit>(
      create: (_) =>
          sl<NutriAiCubit>()..loadRecommendations(_kRecommendationsPrompt),
      child: const _RecommendationsView(),
    );
  }
}

class _RecommendationsView extends StatefulWidget {
  const _RecommendationsView();

  @override
  State<_RecommendationsView> createState() => _RecommendationsViewState();
}

class _RecommendationsViewState extends State<_RecommendationsView> {
  int _selected = 0;

  int _shown = 0;

  void _selectGoal(int index) {
    final cubit = context.read<NutriAiCubit>();
    if (index == _selected || cubit.state.isLoading) return;

    setState(() => _selected = index);
    cubit.loadRecommendations(_kGoalPrompts[index]);
  }

  static int _minutes(String label) {
    final match = RegExp(r'\d+').firstMatch(label);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  RecommendedMeal _toMeal(AppLocalizations l10n, RecipeEntity recipe) {
    return RecommendedMeal(
      name: RecipeLocalization.title(l10n, recipe.id, recipe.title),
      emoji: recipe.emoji,
      minutes: _minutes(recipe.prepTimeLabel),
      kcal: recipe.calories,
      protein: recipe.proteinGrams,
      carbs: recipe.carbsGrams,
      fat: recipe.fatGrams,
    );
  }

  void _openRecipe(BuildContext context, RecipeEntity recipe) {
    Navigator.pushNamed(
      context,
      AppRoutes.recipeDetails,
      arguments: RecipeDetailsArgs(recipeId: recipe.id),
    );
  }

  Future<void> _addToMealPlan(
    BuildContext context,
    RecipeEntity recipe,
  ) async {
    final meal = await context
        .read<NutriAiCubit>()
        .addRecommendationToMealPlan(recipe);

    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);

    if (meal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToAddMealToPlan),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _showAddedSnackBar(context, l10n, meal);
  }

  void _showAddedSnackBar(
    BuildContext context,
    AppLocalizations l10n,
    MealEntity meal,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.mealAddedToPlan(meal.name)),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: l10n.viewMeal,
          onPressed: () {
            if (!context.mounted) return;

            Navigator.pushNamed(
              context,
              AppRoutes.mealDetails,
              arguments: MealDetailsArgs(mealId: meal.id),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final filters = [
      l10n.highProtein,
      l10n.lowCalorie,
      l10n.muscleGain,
    ];

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16, 16, 16, 24,
          ),
          children: [
            // Header
            Row(
              children: [
                const AppBackButton(),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aiRecommendations,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: context.nutriTextPrimary,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        '\u2726 ${l10n.aiRecommendationsSubtitle}',
                        textAlign: TextAlign.start,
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

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < filters.length; i++) ...[
                    _FilterChip(
                      label: filters[i],
                      selected: i == _selected,
                      onTap: () => _selectGoal(i),
                    ),

                    if (i < filters.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            BlocConsumer<NutriAiCubit, NutriAiState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status,
              listener: (context, state) {
                if (state.status == NutriAiStatus.success) {
                  _shown = _selected;
                } else if (state.status == NutriAiStatus.failure &&
                    state.recommendations.isNotEmpty) {
                  // Keep the previous list and put the chip back on it.
                  setState(() => _selected = _shown);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? ''),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              builder: (context, state) {
                final isFailed =
                    state.status == NutriAiStatus.failure &&
                        state.recommendations.isEmpty;

                if (!isFailed && state.recommendations.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (isFailed) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          state.errorMessage ?? '',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.nutriTextSecondary,
                          ),
                        ),
                      ),
                      Center(
                        child: TextButton(
                          onPressed: () => context
                              .read<NutriAiCubit>()
                              .loadRecommendations(_kGoalPrompts[_selected]),
                          child: Text(l10n.retry),
                        ),
                      ),
                    ],
                  );
                }

                final recipes = state.recommendations;

                final refreshing = state.isLoading;

                return Column(
                  children: [
                    if (refreshing)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: LinearProgressIndicator(
                          color: AppColors.aiPurple,
                        ),
                      ),
                    for (final recipe in recipes) ...[
                      Opacity(
                        opacity: refreshing ? 0.45 : 1,
                        child: IgnorePointer(
                          ignoring: refreshing,
                          child: RecommendedMealCard(
                            meal: _toMeal(l10n, recipe),
                            onViewRecipe: () => _openRecipe(context, recipe),
                            onAddToPlan: () =>
                                _addToMealPlan(context, recipe),
                            onSwap: () => context
                                .read<NutriAiCubit>()
                                .swapRecommendation(recipe.id),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              },
            ),

            Center(
              child: Text(
                '\u2726 ${l10n.generatedByNutriAI}',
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
                : context.nutriSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.aiPurple
                  : context.nutriBorder,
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
                  : context.nutriTextPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class RecommendedMealCard extends StatelessWidget {
  final RecommendedMeal meal;
  final VoidCallback? onViewRecipe;
  final VoidCallback? onAddToPlan;
  final VoidCallback? onSwap;

  const RecommendedMealCard({
    super.key,
    required this.meal,
    this.onViewRecipe,
    this.onAddToPlan,
    this.onSwap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.nutriBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.nutriPrimary.withValues(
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
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.nutriTextPrimary,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 13,
                          color: context.nutriTextSecondary,
                        ),

                        const SizedBox(width: 3),

                        Flexible(
                          child: Text(
                            l10n.minutesShort(
                              meal.minutes,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: context.nutriTextSecondary,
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
                  onTap: onViewRecipe ?? () {},
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _ActionButton(
                  label: l10n.addToMealPlan,
                  background: context.nutriPrimary,
                  foreground: context.nutriOnPrimary,
                  onTap: onAddToPlan ?? () {},
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _ActionButton(
                  label: l10n.swap,
                  background: context.nutriBackground,
                  foreground: context.nutriTextPrimary,
                  onTap: onSwap ?? () {},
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
        color: context.nutriBackground,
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
            color: context.nutriPrimary,
          ),

          _Macro(
            value: '${numberFormat.format(meal.carbs ?? 0)} '
                '${l10n.gramUnit}',
            label: l10n.carbs,
            color: context.nutriTextPrimary,
          ),

          _Macro(
            value: '${numberFormat.format(meal.fat ?? 0)} '
                '${l10n.gramUnit}',
            label: l10n.fat,
            color: context.nutriTextPrimary,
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
              style: TextStyle(
                fontSize: 11,
                color: context.nutriTextSecondary,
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
