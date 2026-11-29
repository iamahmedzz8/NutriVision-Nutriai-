import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

import '../../../../core/widgets/dev_navigation_hub.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../meal_tracking/models/meal.dart';
import '../widgets/home_widgets.dart';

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

  const HomeScreen({super.key, this.onSeeAllMeals});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool arabic = false;
  final String userName = 'Ahmed';

  final List<Meal> meals = [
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

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12
        ? 'Good morning'
        : (h < 18 ? 'Good afternoon' : 'Good evening');
  }

  void _addWater() {
    setState(() {
      water = (water + 0.25).clamp(0.0, kGoalWater);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.textTheme.bodyLarge?.color ?? AppColors.lightText;
    final muted = _muted(context);

    final kcal = meals.fold<int>(0, (a, m) => a + m.kcal);
    final prot = meals.fold<double>(0, (a, m) => a + m.protein);
    final carb = meals.fold<double>(0, (a, m) => a + m.carbs);
    final fat = meals.fold<double>(0, (a, m) => a + m.fat);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: DefaultTextStyle.merge(
          style: TextStyle(color: ink),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_greeting, $userName 👋',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Let’s make today count.',
                          style: TextStyle(fontSize: 13.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DevNavigationHub(),
                        ),
                      );
                    },
                    tooltip: 'Developer Screens',
                    icon: Icon(
                      Icons.developer_mode_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),

                  LangToggle(
                    arabic: arabic,
                    onChanged: (v) => setState(() => arabic = v),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              CaloriesCard(kcal: kcal, goal: kGoalKcal),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: MacroCard(
                      label: 'Protein',
                      value: prot,
                      goal: kGoalP,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MacroCard(
                      label: 'Carbs',
                      value: carb,
                      goal: kGoalC,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MacroCard(
                      label: 'Fat',
                      value: fat,
                      goal: kGoalF,
                      color: AppColors.hydrationBlue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Today’s Meals',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onSeeAllMeals,
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (meals.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Center(
                    child: Text(
                      'No meals yet. Add your first meal.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  ),
                ),

              for (final m in meals) ...[
                MealTile(meal: m),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 4),

              WaterBar(water: water, goal: kGoalWater, onTap: _addWater),
            ],
          ),
        ),
      ),
    );
  }
}
