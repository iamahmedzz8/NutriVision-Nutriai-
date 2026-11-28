import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/goals/widgets/goals_card.dart';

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
    if (max <= 0) {
      return 0;
    }
    double raw = (current / max) * 100;
    if (raw > 100) {
      return 100;
    }
    if (raw < 0) {
      return 0;
    }
    return raw.round();
  }

  double? extractNumber(String text) {
    String cleaned = text.replaceAll(',', '').trim();
    RegExpMatch? match = RegExp(r'(\d+(\.\d+)?)').firstMatch(cleaned);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(1)!);
  }

  void editGoalDialog(
    String label,
    String currentText,
    ValueChanged<double> onSaveNumber,
  ) {
    TextEditingController controller = TextEditingController(text: currentText);
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: LightTheme.surface,
          title: Text(
            'Edit $label',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: LightTheme.primaryText,
            ),
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              color: LightTheme.primaryText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: LightTheme.secondaryText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                double? parsed = extractNumber(controller.text);
                if (parsed != null) {
                  onSaveNumber(parsed);
                }
                Navigator.pop(dialogContext);
              },
              child: Text(
                'Save',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: LightTheme.surface,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int caloriesPercent = calculatePercent(
      dailyCaloriesValue,
      dailyCaloriesMax,
    );
    int proteinPercent = calculatePercent(proteinValue, proteinMax);
    int waterPercent = calculatePercent(waterValue, waterMax);
    int weightPercent = calculatePercent(weightValue, weightMax);

    return Scaffold(
      backgroundColor: LightTheme.background,
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: LightTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LightTheme.border),
                ),
                child: Icon(Icons.chevron_left, color: LightTheme.primaryText),
              ),
            ),
          ),
        ),
        title: Text(
          'Goals',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: LightTheme.primaryText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            GoalCard(
              title: 'Daily Calories',
              valueText: '${dailyCaloriesValue.round()} kcal',
              percentage: caloriesPercent,
              barColor: LightTheme.accentOrange,
              onEdit: () {
                editGoalDialog(
                  'Daily Calories',
                  '${dailyCaloriesValue.round()}',
                  (newVal) {
                    setState(() {
                      dailyCaloriesValue = newVal;
                    });
                  },
                );
              },
            ),
            SizedBox(height: 14),
            GoalCard(
              title: 'Protein',
              valueText: '${proteinValue.round()}g',
              percentage: proteinPercent,
              barColor: LightTheme.primary,
              onEdit: () {
                editGoalDialog('Protein', '${proteinValue.round()}', (newVal) {
                  setState(() {
                    proteinValue = newVal;
                  });
                });
              },
            ),
            SizedBox(height: 14),
            GoalCard(
              title: 'Water',
              valueText: '${waterValue}L',
              percentage: waterPercent,
              barColor: LightTheme.hydrationBlue,
              onEdit: () {
                editGoalDialog('Water', '$waterValue', (newVal) {
                  setState(() {
                    waterValue = newVal;
                  });
                });
              },
            ),
            SizedBox(height: 14),
            GoalCard(
              title: 'Weight Goal',
              valueText: '${weightValue}kg',
              percentage: weightPercent,
              barColor: LightTheme.primary,
              onEdit: () {
                editGoalDialog('Weight Goal', '$weightValue', (newVal) {
                  setState(() {
                    weightValue = newVal;
                  });
                });
              },
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.primary,
                      content: Text(
                        'Goals saved',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
                child: Text(
                  'Save Goals',
                  style: TextStyle(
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
