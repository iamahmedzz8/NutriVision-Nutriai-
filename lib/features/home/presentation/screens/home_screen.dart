
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../../../../core/widgets/dev_navigation_hub.dart';
import '../../../meal_tracking/models/meal.dart';
import '../widgets/home_widgets.dart';
import '../widgets/no_meals_state.dart';

Color _muted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSecondaryText
        : AppColors.secondaryText;

const int kGoalKcal = 2200;
const double kGoalP = 140;
const double kGoalC = 250;
const double kGoalF = 70;
const double kGoalWater = 2.5;

class HomeScreen extends StatefulWidget {
  final VoidCallback? onSeeAllMeals;
  final List<Meal>? initialMeals;

  const HomeScreen({
    super.key,
    this.onSeeAllMeals,
    this.initialMeals,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String userName = 'Ahmed';

  late final List<Meal> meals =
      widget.initialMeals ??
          [
            Meal(
              type: 'Breakfast',
              icon: '🥣',
              name: 'Protein Oatmeal',
              time: '8:15',
              kcal: 420,
              protein: 32,
              carbs: 45,
              fat: 11,
            ),
            Meal(
              type: 'Lunch',
              icon: '🍗',
              name: 'Grilled Chicken Bowl',
              time: '1:30',
              kcal: 650,
              protein: 55,
              carbs: 60,
              fat: 18,
            ),
            Meal(
              type: 'Dinner',
              icon: '🐟',
              name: 'Tuna Potato Bowl',
              time: '8:00',
              kcal: 480,
              protein: 45,
              carbs: 15,
              fat: 13,
            ),
          ];

  double water = 1.6;

  String _greeting(bool arabic) {
    final h = DateTime.now().hour;

    if (arabic) {
      if (h < 12) return 'صباح الخير';
      if (h < 18) return 'نهارك سعيد';
      return 'مساء الخير';
    }

    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  void _addWater() {
    setState(() {
      water = (water + 0.25).clamp(
        0.0,
        kGoalWater,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final ink =
        theme.textTheme.bodyLarge?.color ??
            AppColors.lightText;

    final muted = _muted(context);
    final l10n = AppLocalizations.of(context);

    final arabic =
        Localizations.localeOf(context).languageCode == 'ar';

    if (meals.isEmpty) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: NoMealsState(
            onAddMeal: () => Navigator.pushNamed(
              context,
              AppRoutes.searchFood,
            ),
          ),
        ),
      );
    }

    final kcal = meals.fold<int>(
      0,
          (a, m) => a + m.kcal,
    );

    final prot = meals.fold<double>(
      0,
          (a, m) => a + m.protein,
    );

    final carb = meals.fold<double>(
      0,
          (a, m) => a + m.carbs,
    );

    final fat = meals.fold<double>(
      0,
          (a, m) => a + m.fat,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: DefaultTextStyle.merge(
          style: TextStyle(color: ink),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              20, 20, 20, 32,
            ),
            children: [
              // Header
              Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          arabic
                              ? '${_greeting(arabic)}، $userName 👋'
                              : '${_greeting(arabic)}, $userName 👋',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          arabic
                              ? 'لنجعل اليوم مليئًا بالإنجازات.'
                              : 'Let’s make today count.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Developer tools: Debug mode only.
                  if (kDebugMode) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const DevNavigationHub(),
                          ),
                        );
                      },
                      tooltip: arabic
                          ? 'شاشات المطور'
                          : 'Developer Screens',
                      icon: Icon(
                        Icons.developer_mode_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 18),

              // Calories
              CaloriesCard(
                kcal: kcal,
                goal: kGoalKcal,
              ),

              const SizedBox(height: 14),

              // Macronutrients
              Row(
                children: [
                  Expanded(
                    child: MacroCard(
                      label: l10n.protein,
                      value: prot,
                      goal: kGoalP,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MacroCard(
                      label: l10n.carbs,
                      value: carb,
                      goal: kGoalC,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MacroCard(
                      label: l10n.fat,
                      value: fat,
                      goal: kGoalF,
                      color: AppColors.hydrationBlue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Today's meals
              Row(
                children: [
                  Expanded(
                    child: Text(
                      arabic
                          ? 'وجبات اليوم'
                          : 'Today’s Meals',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onSeeAllMeals,
                    child: Text(
                      arabic ? 'عرض الكل' : 'See all',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              for (final m in meals) ...[
                MealTile(meal: m),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 4),

              // Hydration
              WaterBar(
                water: water,
                goal: kGoalWater,
                onTap: _addWater,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
