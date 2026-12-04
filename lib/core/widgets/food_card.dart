import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

import '../../features/meal_tracking/models/food.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final int grams;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;

  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onAdd;

  const FoodCard({
    super.key,
    required this.food,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.onIncrease,
    required this.onDecrease,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          _foodInformation(),
          const SizedBox(height: 14),
          _servingSection(),
          const SizedBox(height: 12),
          _nutritionSection(),
          const SizedBox(height: 12),
          _addButton(),
        ],
      ),
    );
  }

  // Food Information
  Widget _foodInformation() {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFE5F0E9),
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(food.icon, style: const TextStyle(fontSize: 30)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                food.name,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.lightText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                food.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Serving Section
  Widget _servingSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Serving',
          style: TextStyle(fontSize: 15, color: AppColors.secondaryText),
        ),
        Container(
          width: 130,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFEDEADF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StepButton(icon: Icons.remove, onTap: onDecrease),
              Text(
                '${grams}g',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.lightText,
                ),
              ),
              StepButton(icon: Icons.add, onTap: onIncrease),
            ],
          ),
        ),
      ],
    );
  }

  // Nutrition Section
  Widget _nutritionSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F4EF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: MacroItem(
              value: '$kcal',
              label: 'kcal',
              valueColor: AppColors.accentOrange,
            ),
          ),
          Expanded(
            child: MacroItem(value: '${protein.round()}g', label: 'Protein'),
          ),
          Expanded(
            child: MacroItem(value: '${carbs.round()}g', label: 'Carbs'),
          ),
          Expanded(
            child: MacroItem(value: '${fat.round()}g', label: 'Fat'),
          ),
        ],
      ),
    );
  }

  // Add Button
  Widget _addButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onAdd,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: const Text(
          'Add to Meal',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// Serving Step Button
class StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const StepButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Icon(icon, size: 20, color: AppColors.lightText),
    );
  }
}

// Macro Item
class MacroItem extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const MacroItem({
    super.key,
    required this.value,
    required this.label,
    this.valueColor = AppColors.lightText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
        ),
      ],
    );
  }
}