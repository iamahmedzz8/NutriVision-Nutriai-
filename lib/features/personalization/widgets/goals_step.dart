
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
    final saving =
        s.status == PersonalizationStatus.saving;
    final failed =
        s.status == PersonalizationStatus.saveFailed;

    final arabic =
        Localizations.localeOf(context).languageCode ==
            'ar';

    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(
        top: 22,
        bottom: 10,
      ),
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
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.figmaError,
        ),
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
            padding: const EdgeInsets.only(
              bottom: 10,
            ),
            child: OptionCard(
              title: l10n.goalLabel(g),
              selected: s.goal == g,
              onTap: () => cubit.setGoal(g),
            ),
          ),

        if (show && s.goal == null)
          error(l10n.persChooseGoal),

        if (s.targetNeeded) ...[
          const SizedBox(height: 4),

          MetricFieldCard(
            label: l10n.persTargetWeight,
            unit: l10n.persKg,
            initialValue: s.targetWeight,
            onChanged: cubit.setTargetWeight,
            errorText: show && !s.targetValid
                ? l10n.persTargetError
                : null,
          ),
        ],

        // ---- Activity ----

        title(l10n.persActivityTitle),

        for (final a in ActivityLevel.values)
          Padding(
            padding: const EdgeInsets.only(
              bottom: 10,
            ),
            child: OptionCard(
              title: l10n.activityLabel(a),
              subtitle: l10n.activityHint(a),
              selected: s.activityLevel == a,
              onTap: () => cubit.setActivity(a),
            ),
          ),

        if (show && s.activityLevel == null)
          error(l10n.persChooseActivity),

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

        // ---- Allergies ----

        title(l10n.persAllergiesTitle),

        MultiSelectChips(
          options: allergyOptions,
          selected: s.allergies,
          labelOf: l10n.allergyLabel,
          noneLabel: l10n.persNone,
          onToggle: cubit.toggleAllergy,
          onNone: cubit.clearAllergies,
        ),

        // ---- Disliked foods ----

        title(l10n.persDislikedTitle),

        MultiSelectChips(
          options: dislikedOptions,
          selected: s.dislikedFoods,
          labelOf: l10n.dislikedLabel,
          noneLabel: l10n.persNone,
          onToggle: cubit.toggleDisliked,
          onNone: cubit.clearDisliked,
        ),

        // ---- Dietary restrictions ----

        title(l10n.persRestrictionsTitle),

        MultiSelectChips(
          options: restrictionOptions,
          selected: s.dietaryRestrictions,
          labelOf: l10n.restrictionLabel,
          noneLabel: l10n.persNone,
          onToggle: cubit.toggleRestriction,
          onNone: cubit.clearRestrictions,
        ),

        // ---- Optional automatic nutrition goals ----

        if (s.automaticGoalsAvailable) ...[
          title(
            arabic
                ? 'الأهداف الغذائية الشخصية'
                : 'Personalized Nutrition Goals',
          ),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.nutriSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.nutriBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calculate_outlined,
                      color: context.nutriPrimary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        arabic
                            ? 'حساب الأهداف الأولية'
                            : 'Estimate Initial Goals',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color:
                          context.nutriTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Text(
                  arabic
                      ? 'تقدير اختياري للسعرات والعناصر الغذائية اللازمة لتثبيت الوزن، بناءً على بياناتك. هذه الحسابات ليست توصية طبية.'
                      : 'An optional estimate of maintenance calories and macronutrients based on your profile. This is not medical advice.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color:
                    context.nutriTextSecondary,
                  ),
                ),

                const SizedBox(height: 8),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity:
                  ListTileControlAffinity.leading,
                  activeColor: context.nutriPrimary,
                  value: s.automaticGoalsEnabled,
                  onChanged: saving
                      ? null
                      : (value) {
                    cubit
                        .setConfirmedGeneralAdultUse(
                      value ?? false,
                    );
                  },
                  title: Text(
                    arabic
                        ? 'أوافق على استخدام التقديرات العامة للبالغين، وأؤكد أنني لا أحتاج إلى نظام غذائي طبي خاص، ولا تنطبق عليّ حالات الحمل أو الرضاعة.'
                        : 'I agree to use general adult estimates and confirm that I do not require a special medical diet and am not pregnant or breastfeeding.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color:
                      context.nutriTextPrimary,
                    ),
                  ),
                ),

                if (s.automaticGoalsEnabled) ...[
                  const SizedBox(height: 10),

                  MetricFieldCard(
                    label: arabic
                        ? 'هدف شرب المياه اليومي'
                        : 'Daily Drinking Water Target',
                    unit: arabic ? 'لتر' : 'L',
                    initialValue: s.dailyWater,
                    onChanged: cubit.setDailyWater,
                    errorText:
                    show && !s.dailyWaterValid
                        ? (
                        arabic
                            ? 'أدخل قيمة صالحة بين 0.5 و4 لتر.'
                            : 'Enter a valid value between 0.5 and 4 L.'
                    )
                        : null,
                  ),
                ],

                const SizedBox(height: 8),

                Text(
                  arabic
                      ? 'يمكنك استكمال التسجيل دون تفعيل الحساب التلقائي.'
                      : 'You can finish setup without automatic goal calculation.',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                    context.nutriTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],

        // ---- Review + save ----

        const SizedBox(height: 24),

        ReviewCard(state: s),

        if (failed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l10n.persSaveError,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.figmaError,
              ),
            ),
          ),

        const SizedBox(height: 16),

        PersonalizationButton(
          label: failed
              ? l10n.persRetry
              : l10n.persFinish,
          loading: saving,
          onPressed: cubit.submit,
        ),

        const SizedBox(height: 12),
      ],
    );
  }
}
