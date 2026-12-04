
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class GenderSelector extends StatelessWidget {
  const GenderSelector({
    super.key,
    this.isMaleSelected = true,
  });

  // Later: replace with the selected value
  // and an onChanged callback.
  final bool isMaleSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _GenderChip(
          label: l10n.male,
          isSelected: isMaleSelected,
        ),

        _GenderChip(
          label: l10n.female,
          isSelected: !isMaleSelected,
        ),
      ],
    );
  }
}

class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.label,
    required this.isSelected,
  });

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary
            : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? AppColors.primary
              : AppColors.lightBorder,
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(
          color: isSelected
              ? AppColors.white
              : AppColors.lightText,
        ),
      ),
    );
  }
}
