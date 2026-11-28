import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';
import 'package:nutrivision/core/widgets/nutri_bottom_nav_bar.dart';
import 'package:nutrivision/core/widgets/nutri_state_views.dart';
import 'package:nutrivision/features/food_analysis/domain/entities/food_item_entity.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/search_food_cubit.dart';
import 'package:nutrivision/features/food_analysis/presentation/cubit/search_food_state.dart';
import 'package:nutrivision/features/food_analysis/presentation/widgets/food_result_card.dart';
import 'package:nutrivision/features/food_analysis/presentation/widgets/food_search_bar.dart';
import 'package:nutrivision/features/food_analysis/presentation/widgets/selectable_filter_chip.dart';

class SearchFoodScreen extends StatelessWidget {
  final String? targetMealId;

  const SearchFoodScreen({super.key, this.targetMealId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SearchFoodCubit>(
      create: (_) => sl<SearchFoodCubit>()..loadInitial(),
      child: _SearchFoodView(targetMealId: targetMealId),
    );
  }
}

class _SearchFoodView extends StatefulWidget {
  final String? targetMealId;

  const _SearchFoodView({this.targetMealId});

  @override
  State<_SearchFoodView> createState() => _SearchFoodViewState();
}

class _SearchFoodViewState extends State<_SearchFoodView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleNavTab(BuildContext context, NutriNavTab tab) {
    switch (tab) {
      case NutriNavTab.home:
        Navigator.popUntil(context, (route) => route.isFirst);
      case NutriNavTab.meals:
        Navigator.pushNamed(context, AppRoutes.mealDetails);
      case NutriNavTab.ai:
        Navigator.pushNamed(context, AppRoutes.recipeDetails);
      case NutriNavTab.progress:
      case NutriNavTab.profile:
        Navigator.pushNamed(context, AppRoutes.favorites);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            BlocBuilder<SearchFoodCubit, SearchFoodState>(
              builder: (context, state) {
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const AppBackButton(),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Search Food',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: context.nutriTextPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            FoodSearchBar(
                              controller: _searchController,
                              onChanged: (value) {
                                context.read<SearchFoodCubit>().updateQuery(
                                  value,
                                );
                              },
                              onClear: () {
                                _searchController.clear();
                                context.read<SearchFoodCubit>().updateQuery('');
                              },
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Popular Categories',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: context.nutriTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: state.categories.map((category) {
                                return SelectableFilterChip(
                                  label: category,
                                  isSelected:
                                      state.selectedCategory == category,
                                  onTap: () => context
                                      .read<SearchFoodCubit>()
                                      .toggleCategory(category),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  SelectableFilterChip(
                                    label: 'Calories',
                                    isSelected:
                                        state.sortBy == FoodSortBy.calories,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(FoodSortBy.calories),
                                  ),
                                  const SizedBox(width: 6),
                                  SelectableFilterChip(
                                    label: 'Protein',
                                    isSelected:
                                        state.sortBy == FoodSortBy.protein,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(FoodSortBy.protein),
                                  ),
                                  const SizedBox(width: 6),
                                  SelectableFilterChip(
                                    label: 'Carbs',
                                    isSelected:
                                        state.sortBy == FoodSortBy.carbs,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(FoodSortBy.carbs),
                                  ),
                                  const SizedBox(width: 6),
                                  SelectableFilterChip(
                                    label: 'Fat',
                                    isSelected: state.sortBy == FoodSortBy.fat,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(FoodSortBy.fat),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                    if (state.isLoading && state.results.isEmpty)
                      const SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(child: NutriLoadingState()),
                      )
                    else if (state.errorMessage != null)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(
                          child: NutriErrorState(
                            message: state.errorMessage!,
                            onRetry: () =>
                                context.read<SearchFoodCubit>().loadInitial(),
                          ),
                        ),
                      )
                    else if (state.results.isEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(
                          child: NutriEmptyState(
                            emoji: '🔍',
                            title: 'No foods found',
                            message: 'No results matched your search or selected category.',
                            actionLabel: 'Clear filters',
                            onAction: () {
                              _searchController.clear();
                              context.read<SearchFoodCubit>().clearFilters();
                            },
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          108 + bottomInset,
                        ),
                        sliver: SliverList.separated(
                          itemCount: state.results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final food = state.results[index];
                            return FoodResultCard(
                              food: food,
                              activeSort: state.sortBy,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.foodDetails,
                                  arguments: FoodDetailsArgs(
                                    foodId: food.id,
                                    initialFood: food,
                                    targetMealId: widget.targetMealId,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: bottomInset + 16,
              child: NutriBottomNavBar(
                activeTab: NutriNavTab.meals,
                onTabSelected: (tab) => _handleNavTab(context, tab),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
