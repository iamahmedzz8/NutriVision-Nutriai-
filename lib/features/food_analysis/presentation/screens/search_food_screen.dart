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
import 'package:nutrivision/l10n/app_localizations.dart';
import 'package:nutrivision/features/food_analysis/presentation/localization/food_localization.dart';
class SearchFoodScreen extends StatelessWidget {
  final String? targetMealId;

  const SearchFoodScreen({
    super.key,
    this.targetMealId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SearchFoodCubit>(
      create: (_) =>
      sl<SearchFoodCubit>()..loadInitial(),
      child: _SearchFoodView(
        targetMealId: targetMealId,
      ),
    );
  }
}

class _SearchFoodView extends StatefulWidget {
  final String? targetMealId;

  const _SearchFoodView({
    this.targetMealId,
  });

  @override
  State<_SearchFoodView> createState() =>
      _SearchFoodViewState();
}

class _SearchFoodViewState
    extends State<_SearchFoodView> {
  final TextEditingController _searchController =
  TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleNavTab(
      BuildContext context,
      NutriNavTab tab,
      ) {
    switch (tab) {
      case NutriNavTab.home:
        Navigator.popUntil(
          context,
              (route) => route.isFirst,
        );

      case NutriNavTab.meals:
        Navigator.pushNamed(
          context,
          AppRoutes.mealDetails,
        );

      case NutriNavTab.ai:
        Navigator.pushNamed(
          context,
          AppRoutes.recipeDetails,
        );

      case NutriNavTab.progress:
      case NutriNavTab.profile:
        Navigator.pushNamed(
          context,
          AppRoutes.favorites,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final bottomInset =
        MediaQuery.paddingOf(context).bottom;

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
                      padding: const EdgeInsets.fromLTRB(
                        20, 12, 20, 0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            // Header

                            Row(
                              children: [
                                const AppBackButton(),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    l10n.searchFood,
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: context.nutriTextPrimary,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // Barcode lookup button
                                Material(
                                  color: context.nutriIconTint,
                                  borderRadius: BorderRadius.circular(14),

                                  child: IconButton(
                                    tooltip: l10n.scanBarcode,

                                    onPressed: () {
                                      FocusScope.of(context).unfocus();

                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.barcodeLookup,
                                        arguments: BarcodeLookupArgs(
                                          targetMealId: widget.targetMealId,
                                        ),
                                      );
                                    },

                                    icon: Icon(
                                      Icons.qr_code_scanner_rounded,
                                      size: 24,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),


                            const SizedBox(height: 14),

                            // Search field
                            FoodSearchBar(
                              controller:
                              _searchController,
                              onChanged: (value) {
                                context
                                    .read<SearchFoodCubit>()
                                    .updateQuery(value);
                              },
                              onClear: () {
                                _searchController.clear();

                                context
                                    .read<SearchFoodCubit>()
                                    .updateQuery('');
                              },
                            ),

                            const SizedBox(height: 14),

                            // Categories heading
                            Text(
                              l10n.popularCategories,
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color:
                                context.nutriTextPrimary,
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Food categories
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: state.categories
                                  .map((category) {
                                return SelectableFilterChip(
                                  label: FoodLocalization.category(
                                    l10n,
                                    category,
                                  ),
                                  isSelected:
                                  state.selectedCategory ==
                                      category,
                                  onTap: () => context
                                      .read<SearchFoodCubit>()
                                      .toggleCategory(
                                    category,
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 14),

                            // Nutrition sorting
                            SingleChildScrollView(
                              scrollDirection:
                              Axis.horizontal,
                              child: Row(
                                children: [
                                  SelectableFilterChip(
                                    label: l10n.calories,
                                    isSelected:
                                    state.sortBy ==
                                        FoodSortBy.calories,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(
                                      FoodSortBy.calories,
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  SelectableFilterChip(
                                    label: l10n.protein,
                                    isSelected:
                                    state.sortBy ==
                                        FoodSortBy.protein,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(
                                      FoodSortBy.protein,
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  SelectableFilterChip(
                                    label: l10n.carbs,
                                    isSelected:
                                    state.sortBy ==
                                        FoodSortBy.carbs,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(
                                      FoodSortBy.carbs,
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  SelectableFilterChip(
                                    label: l10n.fat,
                                    isSelected:
                                    state.sortBy ==
                                        FoodSortBy.fat,
                                    onTap: () => context
                                        .read<SearchFoodCubit>()
                                        .selectSort(
                                      FoodSortBy.fat,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),

                    // Loading state
                    if (state.isLoading &&
                        state.results.isEmpty)
                      const SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: NutriLoadingState(),
                        ),
                      )

                    // Error state
                    else if (state.errorMessage != null)
                      SliverPadding(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: NutriErrorState(

                            message: switch (state.errorMessage) {
                              'Failed to load foods. Please try again.' =>
                              l10n.failedToLoadFoods,

                              'Unable to search foods right now.' =>
                              l10n.unableToSearchFoods,

                              'Unable to filter by category.' =>
                              l10n.unableToFilterFoods,

                              'Unable to sort foods.' =>
                              l10n.unableToSortFoods,

                              _ => l10n.error,
                            },

                            onRetry: () => context
                                .read<SearchFoodCubit>()
                                .loadInitial(),
                          ),
                        ),
                      )

                    // Empty search results
                    else if (state.results.isEmpty)
                        SliverPadding(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: NutriEmptyState(
                              emoji: '🔍',
                              title: l10n.noFoodsFound,
                              message:
                              l10n.noFoodsFoundMessage,
                              actionLabel: l10n.clearFilters,
                              onAction: () {
                                _searchController.clear();

                                context
                                    .read<SearchFoodCubit>()
                                    .clearFilters();
                              },
                            ),
                          ),
                        )

                      // Search results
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
                              final food =
                              state.results[index];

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
                                      targetMealId:
                                      widget.targetMealId,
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

            // Bottom navigation
            Positioned(
              left: 20,
              right: 20,
              bottom: bottomInset + 16,
              child: NutriBottomNavBar(
                activeTab: NutriNavTab.meals,
                onTabSelected: (tab) =>
                    _handleNavTab(context, tab),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
