import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/goals/cubit/goals_cubit.dart';
import 'package:nutrivision/features/goals/cubit/goals_state.dart';
import 'package:nutrivision/features/goals/domain/entities/user_goals_entity.dart';
import 'package:nutrivision/features/goals/widgets/goals_card.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GoalsCubit>()..loadGoals(),
      child: const _GoalsView(),
    );
  }
}

class _GoalsView extends StatefulWidget {
  const _GoalsView();

  @override
  State<_GoalsView> createState() => _GoalsViewState();
}

class _GoalsViewState extends State<_GoalsView> {
  double dailyCaloriesValue = 2200;
  double dailyCaloriesMax = 3400;

  double proteinValue = 140;
  double proteinMax = 205;

  double waterValue = 2.5;
  double waterMax = 3.9;

  double weightValue = 74;
  double weightMax = 92.5;

  UserGoalsEntity? _loadedGoals;
  bool _hasLoaded = false;

  int calculatePercent(double current, double max) {
    if (!current.isFinite || !max.isFinite || max <= 0) {
      return 0;
    }

    return ((current / max) * 100).clamp(0.0, 100.0).round();
  }

  double? extractNumber(String text) {
    String cleaned = text.trim();

    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      cleaned = cleaned
          .replaceAll(arabicDigits[i], '$i')
          .replaceAll(persianDigits[i], '$i');
    }

    cleaned = cleaned.replaceAll('٫', '.').replaceAll('٬', ',');

    if (RegExp(r'^\d{1,3}(,\d{3})+(\.\d+)?$').hasMatch(cleaned)) {
      cleaned = cleaned.replaceAll(',', '');
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(cleaned)) {
      return null;
    }

    final parsed = double.tryParse(cleaned);

    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      return null;
    }

    return parsed;
  }

  Future<void> editGoalDialog(
    String label,
    String currentText,
    ValueChanged<double> onSaveNumber,
  ) async {
    final l10n = AppLocalizations.of(context);

    String inputValue = currentText;

    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        final formKey = GlobalKey<FormState>();

        return AlertDialog(
          backgroundColor: context.nutriSurface,
          title: Text(
            l10n.editGoal(label),
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: context.nutriTextPrimary,
            ),
          ),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: currentText,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.start,
              onChanged: (value) {
                inputValue = value;
              },
              validator: (value) {
                if (extractNumber(value ?? '') == null) {
                  return l10n.invalidGoalValue;
                }

                return null;
              },
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15,
                color: context.nutriTextPrimary,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                l10n.cancel,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: context.nutriTextSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) {
                  return;
                }

                final parsed = extractNumber(inputValue);

                if (parsed != null) {
                  Navigator.pop(dialogContext, parsed);
                }
              },
              child: Text(
                l10n.save,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: context.nutriOnPrimary,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) return;

    onSaveNumber(result);
  }

  void _applyGoals(UserGoalsEntity goals) {
    setState(() {
      _loadedGoals = goals;
      dailyCaloriesValue = goals.dailyCalories.toDouble();
      proteinValue = goals.dailyProteinGrams.toDouble();
      waterValue = goals.dailyWaterMl / 1000;
      weightValue = goals.targetWeightKg;
    });
  }

  void _saveGoals() {
    final goals = UserGoalsEntity(
      dailyCalories: dailyCaloriesValue.round(),
      dailyProteinGrams: proteinValue.round(),
      dailyCarbsGrams: _loadedGoals?.dailyCarbsGrams ?? 0,
      dailyFatGrams: _loadedGoals?.dailyFatGrams ?? 0,
      dailyWaterMl: (waterValue * 1000).round(),
      targetWeightKg: weightValue,
      goalType: _loadedGoals?.goalType ?? '',
    );

    context.read<GoalsCubit>().saveGoals(goals);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final locale = Localizations.localeOf(context);

    final arabic = locale.languageCode == 'ar';

    final numberFormat = NumberFormat.decimalPattern(locale.toString());

    final caloriesPercent = calculatePercent(
      dailyCaloriesValue,
      dailyCaloriesMax,
    );

    final proteinPercent = calculatePercent(proteinValue, proteinMax);

    final waterPercent = calculatePercent(waterValue, waterMax);

    final weightPercent = calculatePercent(weightValue, weightMax);

    return BlocConsumer<GoalsCubit, GoalsState>(
      listener: (context, state) {
        if (state is GoalsLoaded) {
          _hasLoaded = true;

          if (state.goals != null) {
            _applyGoals(state.goals!);
          }
        } else if (state is GoalsSaved) {
          _loadedGoals = state.goals;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: context.nutriPrimary,
              content: Text(
                l10n.goalsSaved,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: context.nutriOnPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        } else if (state is GoalsError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is GoalsLoading && !_hasLoaded) {
          return Scaffold(
            backgroundColor: context.nutriBackground,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final saving = state is GoalsSaving;

        return Scaffold(
          backgroundColor: context.nutriBackground,
          appBar: AppBar(
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: Center(
                child: InkWell(
                  onTap: () {
                    Navigator.maybePop(context);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: context.nutriSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.nutriBorder),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        arabic ? Icons.chevron_right : Icons.chevron_left,
                        color: context.nutriTextPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            title: Text(
              l10n.goals,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: context.nutriTextPrimary,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              children: [
                GoalCard(
                  title: l10n.dailyCalories,
                  valueText:
                      '${numberFormat.format(dailyCaloriesValue.round())} '
                      '${l10n.kcalUnit}',
                  percentage: caloriesPercent,
                  barColor: LightTheme.accentOrange,
                  onEdit: () {
                    editGoalDialog(
                      l10n.dailyCalories,
                      dailyCaloriesValue.round().toString(),
                      (newVal) {
                        setState(() {
                          dailyCaloriesValue = newVal;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 14),
                GoalCard(
                  title: l10n.protein,
                  valueText:
                      '${numberFormat.format(proteinValue.round())} '
                      '${l10n.gramUnit}',
                  percentage: proteinPercent,
                  barColor: context.nutriPrimary,
                  onEdit: () {
                    editGoalDialog(
                      l10n.protein,
                      proteinValue.round().toString(),
                      (newVal) {
                        setState(() {
                          proteinValue = newVal;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 14),
                GoalCard(
                  title: l10n.water,
                  valueText:
                      '${numberFormat.format(waterValue)} ${l10n.literUnit}',
                  percentage: waterPercent,
                  barColor: LightTheme.hydrationBlue,
                  onEdit: () {
                    editGoalDialog(l10n.water, waterValue.toString(), (newVal) {
                      setState(() {
                        waterValue = newVal;
                      });
                    });
                  },
                ),
                const SizedBox(height: 14),
                GoalCard(
                  title: l10n.weightGoal,
                  valueText:
                      '${numberFormat.format(weightValue)} ${l10n.kilograms}',
                  percentage: weightPercent,
                  barColor: context.nutriPrimary,
                  onEdit: () {
                    editGoalDialog(l10n.weightGoal, weightValue.toString(), (
                      newVal,
                    ) {
                      setState(() {
                        weightValue = newVal;
                      });
                    });
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving ? null : _saveGoals,
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n.saveGoals,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: context.nutriOnPrimary,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
