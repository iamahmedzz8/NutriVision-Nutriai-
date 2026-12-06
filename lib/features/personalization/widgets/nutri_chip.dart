import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
class NutriChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool hasError;

  const NutriChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? context.nutriPrimary
        : (hasError ? AppColors.figmaError : context.nutriBorder);

    return Material(
      color: selected ? context.nutriPrimary : context.nutriSurface,
      shape: StadiumBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? context.nutriOnPrimary : context.nutriTextPrimary,
            ),
          ),
        ),
      ),
    );
  }
}