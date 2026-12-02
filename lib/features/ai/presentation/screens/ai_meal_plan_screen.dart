import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/features/ai/domain/entities/meal_plan_entity.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_cubit.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_state.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

const String _kPlanPrompt = 'Personalized daily meal plan';

class _MealRow {
  final String slot;
  final String name;
  final String emoji;
  final int kcal;
  final int protein;

  const _MealRow({
    required this.slot,
    required this.name,
    required this.emoji,
    required this.kcal,
    required this.protein,
  });
}

class AiMealPlanScreen extends StatelessWidget {
  const AiMealPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NutriAiCubit>(
      create: (_) => sl<NutriAiCubit>()..generatePlan(_kPlanPrompt),
      child: const _MealPlanView(),
    );
  }
}

class _MealPlanView extends StatelessWidget {
  const _MealPlanView();

  static String _slotLabel(AppLocalizations l10n, String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return l10n.breakfast;
      case 'lunch':
        return l10n.lunch;
      case 'dinner':
        return l10n.dinner;
      case 'snack':
      case 'snacks':
        return l10n.snack;
      default:
        return type.isEmpty
            ? type
            : type[0].toUpperCase() + type.substring(1);
    }
  }

  static String _emoji(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return '🥣';
      case 'lunch':
        return '🍗';
      case 'dinner':
        return '🐟';
      case 'snack':
      case 'snacks':
        return '🍎';
      default:
        return '🍽️';
    }
  }

  static List<_MealRow> _rows(AppLocalizations l10n, MealPlanEntity? plan) {
    if (plan == null || plan.days.isEmpty) return const [];

    // The screen shows one day. The plan can hold several; show the first.
    return [
      for (final meal in plan.days.first.meals)
        _MealRow(
          slot: _slotLabel(l10n, meal.type),
          name: meal.foods.map((f) => f.name).join(', '),
          emoji: _emoji(meal.type),
          kcal: meal.calories,
          protein: meal.foods
              .fold<double>(0, (sum, f) => sum + f.proteinGrams)
              .round(),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: BlocBuilder<NutriAiCubit, NutriAiState>(
          builder: (context, state) {
            final meals = _rows(l10n, state.plan);

            final totalKcal = meals.fold<int>(
              0,
              (sum, meal) => sum + meal.kcal,
            );

            final totalProtein = meals.fold<int>(
              0,
              (sum, meal) => sum + meal.protein,
            );

            final hasPlan = state.plan != null;
            final failed = state.status == NutriAiStatus.failure;
            final loading = state.isLoading;
            final swapping = state.swappingMeal;
            final saving = state.savingPlan;
            final planSaved = state.planSaved;
            final busy = loading || swapping || saving;
            // Before the first request starts, treat "initial" as loading.
            final waiting = !hasPlan && !failed;

            void generate() =>
                context.read<NutriAiCubit>().generatePlan(_kPlanPrompt);

            final onRegenerate = generate;

            Future<void> onSwap() async {
              final swapped =
                  await context.read<NutriAiCubit>().swapNextMeal();

              if (!context.mounted || swapped != null) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.somethingWentWrong),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }

            Future<void> onAddToPlan() async {
              final savedCount =
                  await context.read<NutriAiCubit>().savePlan();

              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    savedCount > 0 ? l10n.saved : l10n.somethingWentWrong,
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }

            return ListView(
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

            if (waiting)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.aiPurple,
                  ),
                ),
              )
            else ...[
              if (hasPlan) ...[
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
              ],

              if (failed && state.errorMessage != null) ...[
                _PlanError(
                  message: state.errorMessage!,
                  retryLabel: l10n.retry,
                  onRetry: loading ? null : generate,
                ),

                const SizedBox(height: 10),
              ],

              if (loading && hasPlan)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.aiPurple,
                      ),
                    ),
                  ),
                ),
            ],

            const SizedBox(height: 6),
            ElevatedButton.icon(
              onPressed: busy ? null : onRegenerate,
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
                disabledBackgroundColor: AppColors.aiPurple.withValues(
                  alpha: 0.5,
                ),
                disabledForegroundColor: Colors.white,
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
                Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        (busy || !hasPlan) ? null : onSwap,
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
                    onPressed: (busy || planSaved || !hasPlan)
                        ? null
                        : onAddToPlan,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor:
                      AppColors.primary.withValues(alpha: 0.5),
                      disabledForegroundColor: Colors.white,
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
            );
          },
        ),
      ),
    );
  }
}

class _PlanError extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  const _PlanError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            textAlign: TextAlign.start,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.error,
            ),
          ),

          const SizedBox(height: 6),

          GestureDetector(
            onTap: onRetry,
            child: Text(
              retryLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.aiPurple,
              ),
            ),
          ),
        ],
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
  final _MealRow meal;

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
