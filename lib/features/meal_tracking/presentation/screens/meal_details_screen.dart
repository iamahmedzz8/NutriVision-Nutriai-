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
import 'package:nutrivision/features/meal_tracking/data/datasources/meal_mock_datasource.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/features/meal_tracking/presentation/cubit/meal_details_cubit.dart';
import 'package:nutrivision/features/meal_tracking/presentation/cubit/meal_details_state.dart';
import 'package:nutrivision/features/meal_tracking/presentation/widgets/meal_food_item_tile.dart';

class MealDetailsScreen extends StatelessWidget {
  final String mealId;

  const MealDetailsScreen({
    super.key,
    this.mealId = MealMockDataSource.defaultMealId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MealDetailsCubit>(
      create: (_) => sl<MealDetailsCubit>()..loadMeal(mealId),
      child: _MealDetailsView(mealId: mealId),
    );
  }
}

class _MealDetailsView extends StatelessWidget {
  final String mealId;

  const _MealDetailsView({required this.mealId});

  Future<void> _showEditMealSheet(BuildContext context, MealEntity meal) async {
    final cubit = context.read<MealDetailsCubit>();
    final nameController = TextEditingController(text: meal.name);
    final timeController = TextEditingController(text: meal.timeLabel);
    String selectedType = meal.mealType;
    const mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.nutriSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Meal',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Meal Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: timeController,
                    decoration: const InputDecoration(labelText: 'Time'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: mealTypes.map((type) {
                      return ChoiceChip(
                        label: Text(type),
                        selected: selectedType == type,
                        onSelected: (_) {
                          setSheetState(() => selectedType = type);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  NutriPrimaryButton(
                    label: 'Save Changes',
                    onPressed: () {
                      final trimmedName = nameController.text.trim();
                      final trimmedTime = timeController.text.trim();
                      cubit.updateMealInfo(
                        name: trimmedName.isEmpty ? meal.name : trimmedName,
                        mealType: selectedType,
                        timeLabel: trimmedTime.isEmpty
                            ? meal.timeLabel
                            : trimmedTime,
                      );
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

    nameController.dispose();
    timeController.dispose();
  }

  Future<void> _showChangeServingSheet(BuildContext context) async {
    final cubit = context.read<MealDetailsCubit>();
    double selectedMultiplier = 1.0;
    const multipliers = [0.5, 0.75, 1.25, 1.5, 2.0];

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
                    'Change Serving',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.nutriTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scale all food portions in this meal.',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.nutriTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: multipliers.map((multiplier) {
                      return ChoiceChip(
                        label: Text('${multiplier}x'),
                        selected: selectedMultiplier == multiplier,
                        onSelected: (_) {
                          setSheetState(() => selectedMultiplier = multiplier);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  NutriPrimaryButton(
                    label: 'Apply Serving (${selectedMultiplier}x)',
                    onPressed: () {
                      cubit.scaleServings(selectedMultiplier);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: BlocBuilder<MealDetailsCubit, MealDetailsState>(
          builder: (context, state) {
            if (state.isLoading && state.meal == null) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: NutriLoadingState(),
              );
            }

            if (state.errorMessage != null && state.meal == null) {
              return NutriErrorState(
                message: state.errorMessage!,
                onRetry: () =>
                    context.read<MealDetailsCubit>().loadMeal(mealId),
                onGoBack: () => Navigator.maybePop(context),
              );
            }

            final meal = state.meal;
            if (meal == null) return const SizedBox.shrink();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppBackButton(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: context.nutriTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${meal.mealType} · ${meal.timeLabel}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: context.nutriTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showEditMealSheet(context, meal),
                        tooltip: 'Edit meal',
                        icon: Icon(
                          Icons.edit_outlined,
                          color: context.nutriTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  NutriCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${meal.totalCalories}',
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentOrange,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'kcal total',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: context.nutriTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: MacroStatTile(
                                value: '${meal.totalProtein}g',
                                label: 'Protein',
                                valueColor: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: MacroStatTile(
                                value: '${meal.totalCarbs}g',
                                label: 'Carbs',
                                valueColor: AppColors.accentOrange,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: MacroStatTile(
                                value: '${meal.totalFat}g',
                                label: 'Fat',
                                valueColor: AppColors.hydrationBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Foods in this meal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: context.nutriTextPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.searchFood,
                            arguments: SearchFoodArgs(targetMealId: meal.id),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          '+ Add food',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (meal.items.isEmpty)
                    NutriEmptyState(
                      emoji: '🍽',
                      title: 'No foods in this meal',
                      message: 'Add foods to calculate your meal macros.',
                      actionLabel: 'Add Food',
                      onAction: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.searchFood,
                          arguments: SearchFoodArgs(targetMealId: meal.id),
                        );
                      },
                    )
                  else
                    Column(
                      children: List.generate(meal.items.length, (index) {
                        final item = meal.items[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == meal.items.length - 1 ? 0 : 12,
                          ),
                          child: MealFoodItemTile(
                            item: item,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.foodDetails,
                                arguments: FoodDetailsArgs(
                                  foodId: item.food.id,
                                  initialFood: item.food,
                                  targetMealId: meal.id,
                                ),
                              );
                            },
                            onRemove: () => context
                                .read<MealDetailsCubit>()
                                .removeFood(item.food.id),
                          ),
                        );
                      }),
                    ),
                  const SizedBox(height: 12),
                  NutriPrimaryButton(
                    label: 'Edit Meal',
                    onPressed: () => _showEditMealSheet(context, meal),
                  ),
                  const SizedBox(height: 12),
                  NutriSecondaryButton(
                    label: 'Change serving',
                    onPressed: meal.items.isEmpty
                        ? null
                        : () => _showChangeServingSheet(context),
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
