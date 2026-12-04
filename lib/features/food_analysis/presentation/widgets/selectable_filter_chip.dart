
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class SelectableFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectableFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? AppColors.primary
            : context.nutriSurface,

        borderRadius: BorderRadius.circular(20),

        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),

          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),

              border: isSelected
                  ? null
                  : Border.all(
                color: context.nutriBorder,
              ),
            ),

            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : context.nutriTextPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
