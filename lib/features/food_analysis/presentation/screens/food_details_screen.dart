import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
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
import 'package:nutrivision/l10n/app_localizations.dart';
import 'package:nutrivision/features/food_analysis/presentation/localization/food_localization.dart';
import 'package:nutrivision/core/services/food_image_service.dart';
import 'package:nutrivision/core/widgets/food_image_widget.dart';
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
      create: (_) => sl<FoodDetailsCubit>()
        ..loadFood(
          foodId: foodId,
          initialFood: initialFood,
        ),
      child: _FoodDetailsView(
        foodId: foodId,
        targetMealId: targetMealId,
      ),
    );
  }
}

class _FoodDetailsView extends StatelessWidget {
  final String foodId;
  final String? targetMealId;

  const _FoodDetailsView({
    required this.foodId,
    this.targetMealId,
  });

  Future<void> _onToggleFavorite(
      BuildContext context,
      ) async {
    final cubit = context.read<FoodDetailsCubit>();

    await cubit.toggleFavorite();

    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);

    if (cubit.state.errorMessage ==
        'Failed to update favorite.') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.failedToUpdateFavorite,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }


  Future<void> _showServingSheet(
      BuildContext context,
      double currentGrams,
      ServingUnit servingUnit,

      ) async {
    final cubit = context.read<FoodDetailsCubit>();

    final l10n = AppLocalizations.of(context);

    final isLiquid =
        servingUnit == ServingUnit.milliliters;

    final unitLabel = isLiquid
        ? l10n.milliliterUnit
        : l10n.gramUnit;

    final presets = isLiquid
        ? const [100.0, 250.0, 330.0, 500.0]
        : const [50.0, 100.0, 150.0, 200.0];

    final maxServing = isLiquid ? 1500.0 : 500.0;

    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    double tempGrams = currentGrams;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.nutriSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20, 20, 20, 28,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      // Sheet title
                      Text(
                        l10n.adjustServingSize,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color:
                          sheetContext.nutriTextPrimary,
                        ),
                      ),

                      const SizedBox(height: 12),


                      // Current serving

                      Text(
                        '${numberFormat.format(tempGrams.round())} '
                            '$unitLabel',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Serving presets

                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: presets.map((preset) {
                          final selected =
                              tempGrams.round() == preset.round();

                          return ChoiceChip(
                            label: Text(
                              '${numberFormat.format(preset.round())} '
                                  '$unitLabel',
                            ),
                            selected: selected,
                            onSelected: (_) {
                              setSheetState(() {
                                tempGrams = preset;
                              });
                            },
                          );
                        }).toList(),
                      ),


                      // Serving slider

                      Slider(
                        value: tempGrams
                            .clamp(25.0, maxServing)
                            .toDouble(),

                        min: 25,
                        max: maxServing,

                        divisions: ((maxServing - 25) / 25).round(),

                        activeColor: AppColors.primary,

                        label:
                        '${numberFormat.format(
                          tempGrams.clamp(25.0, maxServing).round(),
                        )} $unitLabel',

                        onChanged: (value) {
                          setSheetState(() {
                            tempGrams = value;
                          });
                        },
                      ),


                      const SizedBox(height: 8),

                      NutriPrimaryButton(
                        label: l10n.applyServing,
                        onPressed: () {
                          if (!cubit.isClosed) {
                            cubit.updateServingGrams(
                              tempGrams,
                            );
                          }

                          Navigator.pop(sheetContext);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onAddToMeal(
      BuildContext context,
      ) async {
    final updatedMeal =
    await context.read<FoodDetailsCubit>().addToMeal(
      mealId: targetMealId,
    );

    if (!context.mounted) return;

    if (updatedMeal == null) {
      final l10n = AppLocalizations.of(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToAddFood),
          behavior: SnackBarBehavior.floating,
        ),
      );

      return;
    }

    final l10n = AppLocalizations.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.addedToMeal(updatedMeal.name),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pushNamed(
      context,
      AppRoutes.mealDetails,
      arguments: MealDetailsArgs(
        mealId: updatedMeal.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    String formatGrams(num amount) {
      return '${numberFormat.format(amount)} '
          '${l10n.gramUnit}';
    }

    return Scaffold(
      backgroundColor: context.nutriBackground,

      body: SafeArea(
        child: BlocBuilder<
            FoodDetailsCubit,
            FoodDetailsState>(
          builder: (context, state) {
            // Loading state
            if (state.isLoading &&
                state.food == null) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: NutriLoadingState(),
              );
            }

            // Error state
            if (state.errorMessage != null &&
                state.food == null) {
              return NutriErrorState(
                message: FoodLocalization.detailsError(
                  l10n,
                  state.errorMessage,
                ),
                onRetry: () => context
                    .read<FoodDetailsCubit>()
                    .loadFood(foodId: foodId),
                onGoBack: () =>
                    Navigator.maybePop(context),
              );
            }

            final food = state.food;

            if (food == null) {
              return const SizedBox.shrink();
            }

            final servingUnitLabel = food.isLiquid
                ? l10n.milliliterUnit
                : l10n.gramUnit;

            final servingText = food.isLiquid
                ? '${numberFormat.format(
              state.servingGrams.round(),
            )} $servingUnitLabel'
                : l10n.servingAmount(
              numberFormat.format(
                state.servingGrams.round(),
              ),
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                20, 12, 20, 28,
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  // Food image / emoji

                  Stack(
                    children: [
                      FoodImageWidget(
                        imageUrl: food.imageUrl,
                        assetPath: FoodImageService.assetFor(food.name),
                        emoji: FoodImageService.emojiFor(
                          food.name,
                          fallback: food.emoji,
                        ),
                        width: double.infinity,
                        height: 230,
                        borderRadius: 24,
                        emojiSize: 74,
                        backgroundColor: context.nutriIconTint,
                        fit: food.source == FoodSource.openFoodFacts
                            ? BoxFit.contain
                            : BoxFit.cover,
                      ),

                      if (Navigator.canPop(context))
                        PositionedDirectional(
                          top: 12,
                          start: 12,
                          child: AppBackButton(
                            backgroundColor: context.nutriSurface
                                .withValues(alpha: 0.85),
                            showBorder: false,
                          ),
                        ),
                    ],
                  ),


                  const SizedBox(height: 12),

                  // Food name
                  Text(
                    FoodLocalization.name(l10n, food),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // Preparation and serving
                  Text(
                    food.preparation.trim().isEmpty
                        ? servingText
                        : '${FoodLocalization.preparation(l10n, food)}'
                        ' · $servingText',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.nutriTextSecondary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Calories
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment:
                    WrapCrossAlignment.center,
                    children: [
                      Text(
                        numberFormat.format(
                          state.calories,
                        ),
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentOrange,
                          height: 1.1,
                        ),
                      ),

                      Text(
                        l10n.kcalUnit,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color:
                          context.nutriTextSecondary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Macronutrient distribution
                  MacroBreakdownBar(
                    proteinGrams: state.protein,
                    carbsGrams: state.carbs,
                    fatGrams: state.fat,
                  ),

                  const SizedBox(height: 12),

                  // Macronutrient cards
                  Row(
                    children: [
                      Expanded(
                        child: MacroStatTile(
                          value: formatGrams(
                            state.protein,
                          ),
                          label: l10n.protein,
                          valueColor: AppColors.primary,
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: MacroStatTile(
                          value: formatGrams(
                            state.carbs,
                          ),
                          label: l10n.carbs,
                          valueColor:
                          AppColors.accentOrange,
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: MacroStatTile(
                          value: formatGrams(
                            state.fat,
                          ),
                          label: l10n.fat,
                          valueColor:
                          AppColors.hydrationBlue,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Nutrition facts
                  NutriCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [

                        InkWell(
                          onTap: () => _showServingSheet(
                            context,
                            state.servingGrams,
                            food.servingUnit,
                          ),

                          borderRadius: BorderRadius.circular(8),

                          child: _NutritionFactRow(
                            label: l10n.servingSize,

                            value:
                            '${numberFormat.format(
                              state.servingGrams.round(),
                            )} $servingUnitLabel',
                          ),
                        ),


                        const SizedBox(height: 14),


                        _NutritionFactRow(
                          label: l10n.fiber,
                          value: state.food!.hasFiberData
                              ? formatGrams(state.fiber)
                              : l10n.nutritionNotAvailable,
                        ),

                        const SizedBox(height: 14),

                        _NutritionFactRow(
                          label: l10n.sugar,
                          value: state.food!.hasSugarData
                              ? formatGrams(state.sugar)
                              : l10n.nutritionNotAvailable,
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Add food to meal
                  NutriPrimaryButton(
                    label: state.isAddingToMeal
                        ? l10n.addingToMeal
                        : l10n.addToMeal,
                    onPressed: state.isAddingToMeal
                        ? null
                        : () => _onAddToMeal(context),
                  ),

                  const SizedBox(height: 12),

                  // Favorite action
                  NutriSecondaryButton(
                    label: state.isFavorite
                        ? l10n.addedToFavorites
                        : l10n.addToFavorites,
                    leading: Icon(
                      state.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                      color: state.isFavorite
                          ? AppColors.figmaError
                          : context.nutriTextPrimary,
                    ),
                    textColor: state.isFavorite
                        ? AppColors.figmaError
                        : null,
                    onPressed: () => _onToggleFavorite(context),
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

  const _NutritionFactRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: context.nutriTextSecondary,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.nutriTextPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
