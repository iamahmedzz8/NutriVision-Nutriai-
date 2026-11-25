import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/core/widgets/food_emoji_badge.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';

class DevNavigationHub extends StatelessWidget {
  const DevNavigationHub({super.key});

  @override
  Widget build(BuildContext context) {
    final destinations = [
      (
        emoji: '🔍',
        title: 'Search Food',
        subtitle: 'Search, categories, nutrient sort & details flow',
        route: AppRoutes.searchFood,
      ),
      (
        emoji: '🍗',
        title: 'Food Details',
        subtitle: 'Macros breakdown, serving size & favorites',
        route: AppRoutes.foodDetails,
      ),
      (
        emoji: '🥗',
        title: 'Meal Details',
        subtitle: 'Meal items, live macro totals & edit actions',
        route: AppRoutes.mealDetails,
      ),
      (
        emoji: '✦',
        title: 'Recipe Details',
        subtitle: 'AI recipe, ingredients, steps & save sync',
        route: AppRoutes.recipeDetails,
      ),
      (
        emoji: '♥',
        title: 'Favorites',
        subtitle: 'Synced Foods, Recipes & Meals tabs',
        route: AppRoutes.favorites,
      ),
    ];

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NutriVision',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: context.nutriTextPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                  tooltip: 'Toggle Light/Dark theme',
                  icon: Icon(
                    context.isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Implemented Screens',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.nutriTextSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ...destinations.map((dest) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NutriCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => Navigator.pushNamed(context, dest.route),
                  child: Row(
                    children: [
                      FoodEmojiBadge(emoji: dest.emoji),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dest.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: context.nutriTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dest.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.nutriTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: context.nutriTextSecondary,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
