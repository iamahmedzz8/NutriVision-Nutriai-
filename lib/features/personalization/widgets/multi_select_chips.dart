import 'package:flutter/material.dart';
import 'nutri_chip.dart';

class MultiSelectChips extends StatelessWidget {
  final List<String> options;
  final List<String> selected;
  final String Function(String key) labelOf;
  final String noneLabel;
  final ValueChanged<String> onToggle;
  final VoidCallback onNone;

  const MultiSelectChips({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.noneLabel,
    required this.onToggle,
    required this.onNone,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        NutriChip(label: noneLabel, selected: selected.isEmpty, onTap: onNone),
        for (final o in options)
          NutriChip(
            label: labelOf(o),
            selected: selected.contains(o),
            onTap: () => onToggle(o),
          ),
      ],
    );
  }
}