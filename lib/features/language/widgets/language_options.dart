import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class LanguageOption extends StatelessWidget {
  const LanguageOption({
    super.key,
    required this.code,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String code;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? context.nutriPrimary : context.nutriSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? context.nutriPrimary : context.nutriBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? context.nutriOnPrimary
                    : context.nutriBorder,
              ),
              child: Text(
                code,
                style: textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? context.nutriPrimary
                      : context.nutriTextPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 15,
                  color: isSelected
                      ? context.nutriOnPrimary
                      : context.nutriTextPrimary,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check,
                color: context.nutriOnPrimary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
