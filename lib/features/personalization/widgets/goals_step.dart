import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../domain/entities/personalization_profile.dart';
import '../presentation/cubit/personalization_cubit.dart';
import '../presentation/cubit/personalization_state.dart';
import 'metric_field_card.dart';
import 'multi_select_chips.dart';
import 'nutri_chip.dart';
import 'option_card.dart';
import 'personalization_button.dart';
import 'personalization_labels.dart';
import 'review_card.dart';

class GoalsStep extends StatelessWidget {
  const GoalsStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonalizationCubit>();
    final s = context.watch<PersonalizationCubit>().state;
    final show = s.showErrors;
    final saving = s.status == PersonalizationStatus.saving;
    final failed = s.status == PersonalizationStatus.saveFailed;

    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: context.nutriTextPrimary,
        ),
      ),
    );

    Widget error(String t) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        t,
        style: const TextStyle(fontSize: 12, color: AppColors.figmaError),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---- Goal ----
        Text(
          l10n.persGoalTitle,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: context.nutriTextPrimary,
          ),
        ),
        const SizedBox(height: 10),
        for (final g in FitnessGoal.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OptionCard(
              title: l10n.goalLabel(g),
              selected: s.goal == g,
              onTap: () => cubit.setGoal(g),
            ),
          ),
        if (show && s.goal == null) error(l10n.persChooseGoal),
        if (s.targetNeeded) ...[
          const SizedBox(height: 4),
          MetricFieldCard(
            label: l10n.persTargetWeight,
            unit: l10n.persKg,
            initialValue: s.targetWeight,
            onChanged: cubit.setTargetWeight,
            errorText: show && !s.targetValid ? l10n.persTargetError : null,
          ),
        ],

        // ---- Activity ----
        title(l10n.persActivityTitle),
        for (final a in ActivityLevel.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OptionCard(
              title: l10n.activityLabel(a),
              subtitle: l10n.activityHint(a),
              selected: s.activityLevel == a,
              onTap: () => cubit.setActivity(a),
            ),
          ),
        if (show && s.activityLevel == null) error(l10n.persChooseActivity),

        // ---- Diet ----
        title(l10n.persDietTitle),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in DietType.values)
              NutriChip(
                label: l10n.dietLabel(d),
                selected: s.dietType == d,
                onTap: () => cubit.setDiet(d),
              ),
          ],
        ),

        // ---- Allergies / dislikes / restrictions ----
        title(l10n.persAllergiesTitle),
        MultiSelectChips(
          options: allergyOptions,
          selected: s.allergies,
          labelOf: l10n.allergyLabel,
          noneLabel: l10n.persNone,
          onToggle: cubit.toggleAllergy,
          onNone: cubit.clearAllergies,
        ),
        title(l10n.persDislikedTitle),
        MultiSelectChips(
          options: dislikedOptions,
          selected: s.dislikedFoods,
          labelOf: l10n.dislikedLabel,
          noneLabel: l10n.persNone,
          onToggle: cubit.toggleDisliked,
          onNone: cubit.clearDisliked,
        ),
        title(l10n.persRestrictionsTitle),
        MultiSelectChips(
          options: restrictionOptions,
          selected: s.dietaryRestrictions,
          labelOf: l10n.restrictionLabel,
          noneLabel: l10n.persNone,
          onToggle: cubit.toggleRestriction,
          onNone: cubit.clearRestrictions,
        ),

        // ---- Review + save ----
        const SizedBox(height: 24),
        ReviewCard(state: s),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l10n.persSaveError,
              style: const TextStyle(fontSize: 13, color: AppColors.figmaError),
            ),
          ),
        const SizedBox(height: 16),
        PersonalizationButton(
          label: failed ? l10n.persRetry : l10n.persFinish,
          loading: saving,
          onPressed: cubit.submit,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}