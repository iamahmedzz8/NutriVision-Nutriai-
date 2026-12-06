import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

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
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: context.nutriCardShadow,
      ),
      child: Column(
        children: [
          _foodInformation(context),
          const SizedBox(height: 14),
          _servingSection(context),
          const SizedBox(height: 12),
          _nutritionSection(context),
          const SizedBox(height: 12),
          _addButton(context),
        ],
      ),
    );
  }

  // Food Information
  Widget _foodInformation(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: context.nutriPrimary.withValues(alpha: 0.1),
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
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: context.nutriTextPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                food.description,
                style: TextStyle(
                  fontSize: 13,
                  color: context.nutriTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Serving Section
  Widget _servingSection(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Serving',
          style: TextStyle(fontSize: 15, color: context.nutriTextSecondary),
        ),
        Container(
          width: 130,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.nutriBackground,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StepButton(icon: Icons.remove, onTap: onDecrease),
              Text(
                '${grams}g',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: context.nutriTextPrimary,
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
  Widget _nutritionSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: context.nutriBackground,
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
  Widget _addButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onAdd,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.nutriPrimary,
          foregroundColor: context.nutriOnPrimary,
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
      child: Icon(icon, size: 20, color: context.nutriTextPrimary),
    );
  }
}

// Macro Item
class MacroItem extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const MacroItem({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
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
            color: valueColor ?? context.nutriTextPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.nutriTextSecondary),
        ),
      ],
    );
  }
}
