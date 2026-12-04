import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/goals/widgets/goals_card.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => GoalsScreenState();
}

class GoalsScreenState extends State<GoalsScreen> {
  double dailyCaloriesValue = 2200;
  double dailyCaloriesMax = 3400;

  double proteinValue = 140;
  double proteinMax = 205;

  double waterValue = 2.5;
  double waterMax = 3.9;

  double weightValue = 74;
  double weightMax = 92.5;

  int calculatePercent(double current, double max) {
    if (!current.isFinite ||
        !max.isFinite ||
        max <= 0) {
      return 0;
    }

    return ((current / max) * 100)
        .clamp(0.0, 100.0)
        .round();
  }

  // Supports English, Arabic and Persian digits.
  double? extractNumber(String text) {
    String cleaned = text.trim();

    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      cleaned = cleaned
          .replaceAll(arabicDigits[i], '$i')
          .replaceAll(persianDigits[i], '$i');
    }

    cleaned = cleaned
        .replaceAll('٫', '.')
        .replaceAll('٬', ',');

    // Accept properly grouped thousands.
    if (RegExp(
      r'^\d{1,3}(,\d{3})+(\.\d+)?$',
    ).hasMatch(cleaned)) {
      cleaned = cleaned.replaceAll(',', '');
    }

    if (!RegExp(
      r'^\d+(\.\d+)?$',
    ).hasMatch(cleaned)) {
      return null;
    }

    final parsed = double.tryParse(cleaned);

    if (parsed == null ||
        !parsed.isFinite ||
        parsed <= 0) {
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
          backgroundColor: LightTheme.surface,

          title: Text(
            l10n.editGoal(label),
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: LightTheme.primaryText,
            ),
          ),

          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: currentText,
              keyboardType:
              const TextInputType.numberWithOptions(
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
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15,
                color: LightTheme.primaryText,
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
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  color: LightTheme.secondaryText,
                ),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() !=
                    true) {
                  return;
                }

                final parsed =
                extractNumber(inputValue);

                if (parsed != null) {
                  Navigator.pop(
                    dialogContext,
                    parsed,
                  );
                }
              },
              child: Text(
                l10n.save,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  color: LightTheme.surface,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final locale = Localizations.localeOf(context);

    final arabic = locale.languageCode == 'ar';

    final numberFormat = NumberFormat.decimalPattern(
      locale.toString(),
    );

    final caloriesPercent = calculatePercent(
      dailyCaloriesValue,
      dailyCaloriesMax,
    );

    final proteinPercent = calculatePercent(
      proteinValue,
      proteinMax,
    );

    final waterPercent = calculatePercent(
      waterValue,
      waterMax,
    );

    final weightPercent = calculatePercent(
      weightValue,
      weightMax,
    );

    return Scaffold(
      backgroundColor: LightTheme.background,

      appBar: AppBar(
        leadingWidth: 64,

        leading: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
          ),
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
                  color: LightTheme.surface,
                  borderRadius:
                  BorderRadius.circular(14),
                  border: Border.all(
                    color: LightTheme.border,
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    arabic
                        ? Icons.chevron_right
                        : Icons.chevron_left,
                    color: LightTheme.primaryText,
                  ),
                ),
              ),
            ),
          ),
        ),

        title: Text(
          l10n.goals,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: LightTheme.primaryText,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16, 12, 16, 24,
        ),
        child: Column(
          children: [
            // Daily calories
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

            // Protein
            GoalCard(
              title: l10n.protein,
              valueText:
              '${numberFormat.format(proteinValue.round())} '
                  '${l10n.gramUnit}',
              percentage: proteinPercent,
              barColor: LightTheme.primary,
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

            // Water
            GoalCard(
              title: l10n.water,
              valueText:
              '${numberFormat.format(waterValue)} '
                  '${l10n.literUnit}',
              percentage: waterPercent,
              barColor: LightTheme.hydrationBlue,
              onEdit: () {
                editGoalDialog(
                  l10n.water,
                  waterValue.toString(),
                      (newVal) {
                    setState(() {
                      waterValue = newVal;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 14),

            // Target weight
            GoalCard(
              title: l10n.weightGoal,
              valueText:
              '${numberFormat.format(weightValue)} '
                  '${l10n.kilograms}',
              percentage: weightPercent,
              barColor: LightTheme.primary,
              onEdit: () {
                editGoalDialog(
                  l10n.weightGoal,
                  weightValue.toString(),
                      (newVal) {
                    setState(() {
                      weightValue = newVal;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            // Save goals
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Persist goals using the repository.

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.primary,
                      content: Text(
                        l10n.goalsSaved,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
                child: Text(
                  l10n.saveGoals,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: LightTheme.surface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
