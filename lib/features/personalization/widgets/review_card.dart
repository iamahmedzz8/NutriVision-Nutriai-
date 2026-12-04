import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

import '../../../l10n/app_localizations.dart';
import '../presentation/cubit/personalization_state.dart';
import 'personalization_labels.dart';

class ReviewCard extends StatelessWidget {
  final PersonalizationState state;
  const ReviewCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sep =
    Localizations.localeOf(context).languageCode == 'ar' ? '، ' : ', ';

    String list(List<String> items, String Function(String) labelOf) =>
        items.isEmpty ? l10n.persNone : items.map(labelOf).join(sep);

    final s = state;
    final rows = <MapEntry<String, String>>[
      MapEntry(l10n.persGender, s.gender == null ? '-' : l10n.genderLabel(s.gender!)),
      MapEntry(l10n.persAge, '${s.age} ${l10n.persYears}'),
      MapEntry(l10n.persHeight, '${s.height} ${l10n.persCm}'),
      MapEntry(l10n.persWeight, '${s.weight} ${l10n.persKg}'),
      if (s.targetWeight.trim().isNotEmpty)
        MapEntry(l10n.persTargetWeight, '${s.targetWeight} ${l10n.persKg}'),
      MapEntry(l10n.persGoal, s.goal == null ? '-' : l10n.goalLabel(s.goal!)),
      MapEntry(l10n.persActivityTitle,
          s.activityLevel == null ? '-' : l10n.activityLabel(s.activityLevel!)),
      MapEntry(l10n.persDietTitle, l10n.dietLabel(s.dietType)),
      MapEntry(l10n.persAllergiesTitle, list(s.allergies, l10n.allergyLabel)),
      MapEntry(l10n.persDislikedTitle, list(s.dislikedFoods, l10n.dislikedLabel)),
      MapEntry(l10n.persRestrictionsTitle,
          list(s.dietaryRestrictions, l10n.restrictionLabel)),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: context.nutriCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.persReviewTitle,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.nutriTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      r.key,
                      style: TextStyle(
                          fontSize: 13, color: context.nutriTextSecondary),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Text(
                      r.value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.nutriTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            l10n.persDisclaimer,
            style: TextStyle(fontSize: 12, color: context.nutriTextSecondary),
          ),
        ],
      ),
    );
  }
}