import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/meal_history/widgets/period_selector.dart';
import 'package:nutrivision/features/progress/widgets/achivements.dart';
import 'package:nutrivision/features/progress/widgets/calories.dart';
import 'package:nutrivision/features/progress/widgets/metric_stat.dart';
import 'package:nutrivision/features/progress/widgets/wight_progress.dart';

class ProgressScreen extends StatefulWidget {
 const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => ProgressScreenState();
}

class ProgressScreenState extends State<ProgressScreen> {
  int selectedPeriod = 0;
  List<String> periods = ['Weekly', 'Monthly', '3 Months'];

  List<double> weightPoints = [78.0, 77.2, 76.4, 75.7, 74.7, 74.0];

  List<String> days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  List<double> calorieBars = [1800, 2050, 1650, 2200, 1850, 2100, 1500];
  int activeDayIndex = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LightTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Progress',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: LightTheme.primaryText,
                ),
              ),
              SizedBox(height: 16),
              PeriodSelectorBar(
                options: periods,
                selectedIndex: selectedPeriod,
                onChanged: (index) {
                  setState(() {
                    selectedPeriod = index;
                  });
                },
              ),
              SizedBox(height: 16),
              WeightProgressCard(
                title: 'Weight Progress',
                summaryText: '78kg → 74kg',
                weights: weightPoints,
              ),
              SizedBox(height: 16),
              CaloriesBarCard(
                title: 'Calories',
                averageText: 'Avg 1,980 kcal',
                dayLabels: days,
                values: calorieBars,
                highlightIndex: activeDayIndex,
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      label: 'Protein',
                      value: 'Avg 132g/day',
                      progress: 0.82,
                      progressColor: LightTheme.primary,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: MetricStatCard(
                      label: 'Water',
                      value: '2.1L',
                      progress: 0.78,
                      progressColor: LightTheme.hydrationBlue,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: MetricStatCard(
                      label: 'Activity',
                      value: '4/5',
                      progress: 0.80,
                      progressColor: LightTheme.accentOrange,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  AchievementBadge(
                    emoji: '🔥',
                    title: '7 Day Streak',
                  ),
                  AchievementBadge(
                    emoji: '💪',
                    title: 'Protein Goal Hit',
                  ),
                  AchievementBadge(
                    emoji: '🥗',
                    title: '25 Healthy Meals',
                  ),
                  AchievementBadge(
                    emoji: '🎯',
                    title: 'Calorie Goal Achieved',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}