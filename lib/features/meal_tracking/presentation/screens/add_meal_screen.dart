import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

import '../../../../core/widgets/food_card.dart';
import '../../models/food.dart';
import '../../models/meal.dart';

const List<Food> kFoods = [
  Food(
    name: 'Chicken Breast',
    icon: '🍗',
    description: 'Grilled · 100g',
    kcal: 165,
    p: 31,
    c: 0,
    f: 3.6,
  ),
  Food(
    name: 'Rice',
    icon: '🍚',
    description: 'Cooked · 100g',
    kcal: 130,
    p: 2.7,
    c: 28,
    f: 0.3,
  ),
  Food(
    name: 'Egg',
    icon: '🥚',
    description: 'Boiled · 100g',
    kcal: 155,
    p: 13,
    c: 1.1,
    f: 11,
  ),
  Food(
    name: 'Salmon',
    icon: '🐟',
    description: 'Grilled · 100g',
    kcal: 208,
    p: 20,
    c: 0,
    f: 13,
  ),
  Food(
    name: 'Banana',
    icon: '🍌',
    description: 'Fresh · 100g',
    kcal: 89,
    p: 1.1,
    c: 23,
    f: 0.3,
  ),
];

const List<String> kMealTypes = [
  'Breakfast',
  'Lunch',
  'Dinner',
  'Snacks',
  'Drinks',
];

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  String type = 'Lunch';
  Food food = kFoods.first;
  int grams = 200;

  int get kcal => (food.kcal * grams / 100).round();
  double get protein => food.p * grams / 100;
  double get carbs => food.c * grams / 100;
  double get fat => food.f * grams / 100;

  void _changeGrams(int amount) {
    setState(() {
      grams = (grams + amount).clamp(50, 1000).toInt();
    });
  }

  void _save() {
    final now = TimeOfDay.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final time = '$hour:${now.minute.toString().padLeft(2, '0')}';

    Navigator.of(context).pop(
      Meal(
        type: type,
        icon: food.icon,
        name: food.name,
        time: time,
        kcal: kcal,
        protein: protein,
        carbs: carbs,
        fat: fat,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Header
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.lightBorder),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 28,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Add a Meal',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.lightText,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Search and Scan
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: '🔍',
                      title: 'Search Food',
                      onTap: () {
                        // Search screen navigation will be added here.
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ActionCard(
                      icon: '📷',
                      title: 'Scan Food',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Food scanning coming soon!'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Meal Categories
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: kMealTypes.map((mealType) {
                    final selected = type == mealType;

                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: GestureDetector(
                        onTap: () => setState(() => type = mealType),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.lightBorder,
                            ),
                          ),
                          child: Text(
                            mealType,
                            style: TextStyle(
                              fontSize: 14,
                              color: selected
                                  ? AppColors.white
                                  : AppColors.lightText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              FoodCard(
                food: food,
                grams: grams,
                kcal: kcal,
                protein: protein,
                carbs: carbs,
                fat: fat,
                onIncrease: () => _changeGrams(50),
                onDecrease: () => _changeGrams(-50),
                onAdd: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.lightText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}