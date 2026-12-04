import 'package:flutter/material.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../domain/entities/personalization_profile.dart';
import 'nutri_chip.dart';

class GenderChips extends StatelessWidget {
  final Gender? selected;
  final ValueChanged<Gender> onSelected;
  final bool hasError;

  const GenderChips({
    super.key,
    required this.selected,
    required this.onSelected,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 10,
      children: [
        NutriChip(
          label: l10n.persMale,
          selected: selected == Gender.male,
          hasError: hasError && selected == null,
          onTap: () => onSelected(Gender.male),
        ),
        NutriChip(
          label: l10n.persFemale,
          selected: selected == Gender.female,
          hasError: hasError && selected == null,
          onTap: () => onSelected(Gender.female),
        ),
      ],
    );
  }
}