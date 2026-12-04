import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';


import '../presentation/cubit/personalization_cubit.dart';
import 'gender_chips.dart';
import 'metric_field_card.dart';
import 'personalization_button.dart';

class BodyInfoStep extends StatelessWidget {
  const BodyInfoStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonalizationCubit>();
    final s = context.watch<PersonalizationCubit>().state;
    final show = s.showErrors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.persBodySubtitle,
          style: TextStyle(fontSize: 14, color: context.nutriTextSecondary),
        ),
        const SizedBox(height: 16),
        MetricFieldCard(
          label: l10n.persHeight,
          unit: l10n.persCm,
          initialValue: s.height,
          onChanged: cubit.setHeight,
          errorText: show && !s.heightValid ? l10n.persHeightError : null,
        ),
        const SizedBox(height: 12),
        MetricFieldCard(
          label: l10n.persWeight,
          unit: l10n.persKg,
          initialValue: s.weight,
          onChanged: cubit.setWeight,
          errorText: show && !s.weightValid ? l10n.persWeightError : null,
        ),
        const SizedBox(height: 12),
        MetricFieldCard(
          label: l10n.persAge,
          unit: l10n.persYears,
          initialValue: s.age,
          decimal: false,
          onChanged: cubit.setAge,
          errorText: show && !s.ageValid ? l10n.persAgeError : null,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.persGenderHint,
          style: TextStyle(fontSize: 12, color: context.nutriTextSecondary),
        ),
        const SizedBox(height: 8),
        GenderChips(
          selected: s.gender,
          onSelected: cubit.setGender,
          hasError: show,
        ),
        if (show && s.gender == null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.persChooseGender,
              style: const TextStyle(fontSize: 12, color: AppColors.figmaError),
            ),
          ),
        const SizedBox(height: 24),
        PersonalizationButton(label: l10n.persContinue, onPressed: cubit.next),
      ],
    );
  }
}