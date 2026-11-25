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
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/food_details_cubit.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/food_details_state.dart';
import 'package:nutrivision/features/food_analysis/presentation/widgets/macro_breakdown_bar.dart';

class FoodDetailsScreen extends StatelessWidget {
  final String foodId;
  final FoodItemEntity? initialFood;
  final String? targetMealId;

  const FoodDetailsScreen({
    super.key,
    required this.foodId,
    this.initialFood,
    this.targetMealId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FoodDetailsCubit>(
      create: (_) =>
          sl<FoodDetailsCubit>()
            ..loadFood(foodId: foodId, initialFood: initialFood),
      child: _FoodDetailsView(foodId: foodId, targetMealId: targetMealId),
    );
  }
}

class _FoodDetailsView extends StatelessWidget {
  final String foodId;
  final String? targetMealId;

  const _FoodDetailsView({required this.foodId, this.targetMealId});

  Future<void> _showServingSheet(
    BuildContext context,
    double currentGrams,
  ) async {
    final cubit = context.read<FoodDetailsCubit>();
    double tempGrams = currentGrams;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.nutriSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adjust Serving Size',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tempGrams.round()}g',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [50.0, 100.0, 150.0, 200.0].map((preset) {
                          final selected = tempGrams.round() == preset.round();
                          return ChoiceChip(
                            label: Text('${preset.round()}g'),
                            selected: selected,
                            onSelected: (_) {
                              setSheetState(() => tempGrams = preset);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  Slider(
                    value: tempGrams.clamp(25, 500),
                    min: 25,
                    max: 500,
                    divisions: 19,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setSheetState(() => tempGrams = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  NutriPrimaryButton(
                    label: 'Apply Serving',
                    onPressed: () {
                      cubit.updateServingGrams(tempGrams);
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onAddToMeal(BuildContext context) async {
    final updatedMeal = await context.read<FoodDetailsCubit>().addToMeal(
      mealId: targetMealId,
    );
    if (!context.mounted || updatedMeal == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added to ${updatedMeal.name}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushNamed(
      context,
      AppRoutes.mealDetails,
      arguments: MealDetailsArgs(mealId: updatedMeal.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: BlocBuilder<FoodDetailsCubit, FoodDetailsState>(
          builder: (context, state) {
            if (state.isLoading && state.food == null) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: NutriLoadingState(),
              );
            }

            if (state.errorMessage != null && state.food == null) {
              return NutriErrorState(
                message: state.errorMessage!,
                onRetry: () =>
                    context.read<FoodDetailsCubit>().loadFood(foodId: foodId),
                onGoBack: () => Navigator.maybePop(context),
              );
            }

            final food = state.food;
            if (food == null) return const SizedBox.shrink();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 230,
                        decoration: BoxDecoration(
                          color: context.nutriIconTint,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          food.emoji,
                          style: const TextStyle(fontSize: 74, height: 1.1),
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
                  const SizedBox(height: 12),
                  Text(
                    food.name,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${food.preparation} · ${state.servingGrams.round()}g serving',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.nutriTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${state.calories}',
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentOrange,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'kcal',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: context.nutriTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  MacroBreakdownBar(
                    proteinGrams: state.protein,
                    carbsGrams: state.carbs,
                    fatGrams: state.fat,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: MacroStatTile(
                          value: '${state.protein}g',
                          label: 'Protein',
                          valueColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroStatTile(
                          value: '${state.carbs}g',
                          label: 'Carbs',
                          valueColor: AppColors.accentOrange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroStatTile(
                          value: '${state.fat}g',
                          label: 'Fat',
                          valueColor: AppColors.hydrationBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  NutriCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () =>
                              _showServingSheet(context, state.servingGrams),
                          borderRadius: BorderRadius.circular(8),
                          child: _NutritionFactRow(
                            label: 'Serving Size',
                            value: '${state.servingGrams.round()}g',
                          ),
                        ),
                        const SizedBox(height: 14),
                        _NutritionFactRow(
                          label: 'Fiber',
                          value: '${state.fiber}g',
                        ),
                        const SizedBox(height: 14),
                        _NutritionFactRow(
                          label: 'Sugar',
                          value: '${state.sugar}g',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  NutriPrimaryButton(
                    label: state.isAddingToMeal ? 'Adding...' : 'Add to Meal',
                    onPressed: state.isAddingToMeal
                        ? null
                        : () => _onAddToMeal(context),
                  ),
                  const SizedBox(height: 12),
                  NutriSecondaryButton(
                    label: state.isFavorite
                        ? 'Added to Favorites'
                        : 'Add to Favorites',
                    leading: Icon(
                      state.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                      color: state.isFavorite
                          ? AppColors.figmaError
                          : context.nutriTextPrimary,
                    ),
                    textColor: state.isFavorite ? AppColors.figmaError : null,
                    onPressed: () =>
                        context.read<FoodDetailsCubit>().toggleFavorite(),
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

class _NutritionFactRow extends StatelessWidget {
  final String label;
  final String value;

  const _NutritionFactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: context.nutriTextSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: context.nutriTextPrimary,
          ),
        ),
      ],
    );
  }
}
