import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

class PlannedMeal {
  final String slot;
  final String name;
  final String emoji;
  final int minutes;
  final int kcal;
  final int protein;

  const PlannedMeal({
    required this.slot,
    required this.name,
    required this.emoji,
    required this.minutes,
    required this.kcal,
    required this.protein,
  });
}

class AiMealPlanScreen extends StatelessWidget {
  const AiMealPlanScreen({super.key});

  static const List<PlannedMeal> _meals = [
    PlannedMeal(
      slot: 'Breakfast',
      name: 'Protein Oatmeal',
      emoji: '🥣',
      minutes: 10,
      kcal: 420,
      protein: 32,
    ),
    PlannedMeal(
      slot: 'Lunch',
      name: 'Grilled Chicken Bowl',
      emoji: '🍗',
      minutes: 25,
      kcal: 580,
      protein: 55,
    ),
    PlannedMeal(
      slot: 'Dinner',
      name: 'Tuna Potato Bowl',
      emoji: '🐟',
      minutes: 15,
      kcal: 460,
      protein: 45,
    ),
    PlannedMeal(
      slot: 'Snack',
      name: 'Greek Yogurt & Berries',
      emoji: '🍎',
      minutes: 5,
      kcal: 180,
      protein: 18,
    ),
  ];

  int get _totalKcal => _meals.fold(0, (sum, m) => sum + m.kcal);
  int get _totalProtein => _meals.fold(0, (sum, m) => sum + m.protein);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => Navigator.maybePop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.lightBorder),
                    ),
                    child: const Icon(Icons.chevron_left),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your AI Meal Plan',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.lightText,
                        ),
                      ),
                      Text(
                        '\u2726 Personalized for your goal',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.aiPurple,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SummaryCard(kcal: _totalKcal, protein: _totalProtein),
            const SizedBox(height: 12),
            for (final meal in _meals) ...[
              _PlannedMealTile(meal: meal),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text('Regenerate with AI'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.aiPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.lightSurface,
                        foregroundColor: AppColors.lightText,
                        side: const BorderSide(color: AppColors.lightBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Swap Meal'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Add to Plan'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int kcal;
  final int protein;

  const _SummaryCard({required this.kcal, required this.protein});

  String _format(int n) {
    final s = n.toString();
    return s.length > 3 ? '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}' : s;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.aiPurple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            _format(kcal),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.lightText,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'kcal / day',
            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
          ),
          const SizedBox(width: 10),
          const Text('\u00b7', style: TextStyle(color: AppColors.secondaryText)),
          const SizedBox(width: 10),
          Text(
            '${protein}g Protein',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlannedMealTile extends StatelessWidget {
  final PlannedMeal meal;

  const _PlannedMealTile({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(meal.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      meal.slot,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.timer_outlined,
                        size: 11, color: AppColors.secondaryText),
                    const SizedBox(width: 2),
                    Text(
                      '${meal.minutes} min',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${meal.kcal} kcal',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.lightText,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${meal.protein}g protein',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
