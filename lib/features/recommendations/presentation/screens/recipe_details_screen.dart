import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';
import 'package:nutrivision/core/widgets/macro_stat_tile.dart';
import 'package:nutrivision/core/widgets/nutri_buttons.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/core/widgets/nutri_state_views.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/recommendations/presentation/cubit/recipe_details_cubit.dart';
import 'package:nutrivision/features/recommendations/presentation/cubit/recipe_details_state.dart';

class RecipeDetailsScreen extends StatelessWidget {
  final String recipeId;

  const RecipeDetailsScreen({
    super.key,
    this.recipeId = 'recipe_lemon_herb_chicken_bowl',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RecipeDetailsCubit>(
      create: (_) => sl<RecipeDetailsCubit>()..loadRecipe(recipeId),
      child: _RecipeDetailsView(recipeId: recipeId),
    );
  }
}

class _RecipeDetailsView extends StatelessWidget {
  final String recipeId;

  const _RecipeDetailsView({required this.recipeId});

  Future<void> _onAddToMealPlan(BuildContext context) async {
    final meal = await context.read<RecipeDetailsCubit>().addToMealPlan();
    if (!context.mounted || meal == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.name} added to your meal plan'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Meal',
          onPressed: () {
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

  Future<void> _onSaveRecipe(BuildContext context) async {
    final isSaved = await context.read<RecipeDetailsCubit>().toggleSaveRecipe();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved ? 'Recipe saved to Favorites' : 'Removed from Favorites',
        ),
        behavior: SnackBarBehavior.floating,
        action: isSaved
            ? SnackBarAction(
                label: 'Favorites',
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.favorites,
                    arguments: const FavoritesArgs(
                      initialTab: FavoriteType.recipe,
                    ),
                  );
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: BlocBuilder<RecipeDetailsCubit, RecipeDetailsState>(
          builder: (context, state) {
            if (state.isLoading && state.recipe == null) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: NutriLoadingState(),
              );
            }

            if (state.errorMessage != null && state.recipe == null) {
              return NutriErrorState(
                message: state.errorMessage!,
                onRetry: () =>
                    context.read<RecipeDetailsCubit>().loadRecipe(recipeId),
                onGoBack: () => Navigator.maybePop(context),
              );
            }

            final recipe = state.recipe;
            if (recipe == null) return const SizedBox.shrink();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Semantics(
                        label: recipe.description,
                        child: Container(
                          width: double.infinity,
                          height: 190,
                          decoration: BoxDecoration(
                            color: context.nutriIconTint,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            recipe.emoji,
                            style: const TextStyle(fontSize: 61, height: 1.1),
                          ),
                        ),
                      ),
                      if (Navigator.canPop(context))
                        Positioned(
                          top: 12,
                          left: 12,
                          child: AppBackButton(
                            backgroundColor: context.nutriSurface.withValues(
                              alpha: 0.85,
                            ),
                            showBorder: false,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (recipe.isAiGenerated) ...[
                        Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.aiPurple,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '✦ AI Generated',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        '★ ${recipe.rating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: MacroStatTile(
                          value: '${recipe.calories}',
                          label: 'kcal',
                          valueColor: AppColors.accentOrange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroStatTile(
                          value: '${recipe.proteinGrams}g',
                          label: 'Protein',
                          valueColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroStatTile(
                          value: recipe.prepTimeLabel,
                          label: 'Time',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroStatTile(
                          value: recipe.difficulty,
                          label: 'Level',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  NutriCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(recipe.ingredients.length, (
                        index,
                      ) {
                        final ingredient = recipe.ingredients[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == recipe.ingredients.length - 1
                                ? 0
                                : 14,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '• ',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: context.nutriTextPrimary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  ingredient,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: context.nutriTextPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Steps',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Column(
                    children: List.generate(recipe.steps.length, (index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == recipe.steps.length - 1 ? 0 : 10,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                recipe.steps[index],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: context.nutriTextPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: NutriPrimaryButton(
                          label: state.isAddingToMealPlan
                              ? 'Adding...'
                              : 'Add to Meal Plan',
                          onPressed: state.isAddingToMealPlan
                              ? null
                              : () => _onAddToMealPlan(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: NutriSecondaryButton(
                          label: state.isSaved ? 'Saved' : 'Save Recipe',
                          leading: state.isSaved
                              ? const Icon(
                                  Icons.favorite_rounded,
                                  size: 18,
                                  color: AppColors.figmaError,
                                )
                              : null,
                          textColor: state.isSaved
                              ? AppColors.figmaError
                              : null,
                          onPressed: () => _onSaveRecipe(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
