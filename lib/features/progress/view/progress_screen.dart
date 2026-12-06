
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/meal_history/widgets/period_selector.dart';
import 'package:nutrivision/features/progress/widgets/achivements.dart';
import 'package:nutrivision/features/progress/widgets/calories.dart';
import 'package:nutrivision/features/progress/widgets/metric_stat.dart';
import 'package:nutrivision/features/progress/widgets/wight_progress.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() =>
      ProgressScreenState();
}

class ProgressScreenState extends State<ProgressScreen> {
  int selectedPeriod = 0;

  List<double> weightPoints = [
    78.0,
    77.2,
    76.4,
    75.7,
    74.7,
    74.0,
  ];

  List<double> calorieBars = [
    1800,
    2050,
    1650,
    2200,
    1850,
    2100,
    1500,
  ];

  int activeDayIndex = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final locale =
    Localizations.localeOf(context).toString();

    final numberFormat =
    NumberFormat.decimalPattern(locale);

    final periods = [
      l10n.weekly,
      l10n.monthly,
      l10n.threeMonths,
    ];

    final days = [
      l10n.mondayShort,
      l10n.tuesdayShort,
      l10n.wednesdayShort,
      l10n.thursdayShort,
      l10n.fridayShort,
      l10n.saturdayShort,
      l10n.sundayShort,
    ];


    final weightSummary = weightPoints.isEmpty
        ? '—'
        : '${numberFormat.format(weightPoints.first)} '
        '${l10n.kilograms} → '
        '${numberFormat.format(weightPoints.last)} '
        '${l10n.kilograms}';


    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16, 16, 16, 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen title
              Text(
                l10n.yourProgress,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: context.nutriTextPrimary,
                ),
              ),

              const SizedBox(height: 16),

              // Period selector
              PeriodSelectorBar(
                options: periods,
                selectedIndex: selectedPeriod,
                onChanged: (index) {
                  setState(() {
                    selectedPeriod = index;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Weight progress
              WeightProgressCard(
                title: l10n.weightProgress,
                summaryText: weightPoints.isNotEmpty
                    ? weightSummary
                    : '—',
                weights: weightPoints,
              ),

              const SizedBox(height: 16),

              // Calories chart
              CaloriesBarCard(
                title: l10n.calories,
                averageText: l10n.averageCalories(
                  numberFormat.format(1980),
                ),
                dayLabels: days,
                values: calorieBars,
                highlightIndex: activeDayIndex,
              ),

              const SizedBox(height: 16),

              // Nutrition and activity statistics
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      label: l10n.protein,
                      value: l10n.averageProtein(132),
                      progress: 0.82,
                      progressColor: context.nutriPrimary,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: MetricStatCard(
                      label: l10n.water,
                      value:
                      '${numberFormat.format(2.1)} '
                          '${l10n.literUnit}',
                      progress: 0.78,
                      progressColor:
                      LightTheme.hydrationBlue,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: MetricStatCard(
                      label: l10n.activity,
                      value: '4/5',
                      progress: 0.80,
                      progressColor:
                      LightTheme.accentOrange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Achievements
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  AchievementBadge(
                    emoji: '🔥',
                    title: l10n.sevenDayStreak,
                  ),

                  AchievementBadge(
                    emoji: '💪',
                    title: l10n.proteinGoalHit,
                  ),

                  AchievementBadge(
                    emoji: '🥗',
                    title: l10n.healthyMealsAchievement,
                  ),

                  AchievementBadge(
                    emoji: '🎯',
                    title: l10n.calorieGoalAchieved,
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
