import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

class GenderSelector extends StatelessWidget {
  const GenderSelector({super.key, this.isMaleSelected = true});

  // Later: replace with the selected value and an onChanged callback
  final bool isMaleSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _GenderChip(label: 'Male', isSelected: isMaleSelected),
        const SizedBox(width: 8),
        _GenderChip(label: 'Female', isSelected: !isMaleSelected),
      ],
    );
  }
}

class _GenderChip extends StatelessWidget {
  const _GenderChip({required this.label, required this.isSelected});

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.lightBorder,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: isSelected ? AppColors.white : AppColors.lightText,
        ),
      ),
    );
  }
}