
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/meal_history/widgets/period_selector.dart';
import 'package:nutrivision/features/progress/cubit/progress_cubit.dart';
import 'package:nutrivision/features/progress/cubit/progress_state.dart';
import 'package:nutrivision/features/progress/widgets/achivements.dart';
import 'package:nutrivision/features/progress/widgets/calories.dart';
import 'package:nutrivision/features/progress/widgets/metric_stat.dart';
import 'package:nutrivision/features/progress/widgets/wight_progress.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      sl<ProgressCubit>()..load(
        ProgressPeriod.weekly,
      ),
      child: const _ProgressView(),
    );
  }
}

class _ProgressView extends StatefulWidget {
  const _ProgressView();

  @override
  State<_ProgressView> createState() =>
      _ProgressViewState();
}

class _ProgressViewState
    extends State<_ProgressView> {
  int selectedPeriod = 0;

  ProgressPeriod get _period =>
      ProgressPeriod.values[selectedPeriod];

  // ==============================
  // Add weight dialog
  // ==============================

  Future<void> _showAddWeightDialog(
      BuildContext context,
      ) async {
    final l10n = AppLocalizations.of(context);

    final cubit =
    context.read<ProgressCubit>();

    var input = '';

    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: context.nutriSurface,

          title: Text(
            l10n.weight,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: context.nutriTextPrimary,
            ),
          ),

          content: TextFormField(
            keyboardType:
            const TextInputType.numberWithOptions(
              decimal: true,
            ),

            decoration: InputDecoration(
              labelText: l10n.kilograms,
            ),

            onChanged: (value) {
              input = value;
            },

            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              color: context.nutriTextPrimary,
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
                final parsed = double.tryParse(
                  input.replaceAll(',', '.'),
                );

                if (parsed != null &&
                    parsed.isFinite &&
                    parsed > 0) {
                  Navigator.pop(
                    dialogContext,
                    parsed,
                  );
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

    if (!mounted ||
        cubit.isClosed ||
        result == null) {
      return;
    }

    await cubit.addWeight(result);
  }

  // ==============================
  // Chart labels
  // ==============================

  String _barLabel(
      DateTime date,
      String locale,
      ) {
    return switch (_period) {
      ProgressPeriod.weekly =>
          DateFormat.E(locale).format(date),

      ProgressPeriod.monthly =>
          DateFormat.d(locale).format(date),

      ProgressPeriod.threeMonths =>
          DateFormat.MMM(locale).format(date),
    };
  }

  // ==============================
  // Screen
  // ==============================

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

    return Scaffold(
      backgroundColor: context.nutriBackground,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24,
          ),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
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

              PeriodSelectorBar(
                options: periods,
                selectedIndex: selectedPeriod,

                onChanged: (index) {
                  setState(() {
                    selectedPeriod = index;
                  });

                  context.read<ProgressCubit>().load(
                    _period,
                  );
                },
              ),

              const SizedBox(height: 16),

              BlocBuilder<ProgressCubit, ProgressState>(
                builder: (context, state) {
                  // ==============================
                  // Loading
                  // ==============================

                  if (state is ProgressLoading ||
                      state is ProgressInitial) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 48,
                      ),

                      child: Center(
                        child:
                        CircularProgressIndicator(),
                      ),
                    );
                  }

                  // ==============================
                  // Error
                  // ==============================

                  if (state is ProgressError) {
                    return Padding(
                      padding:
                      const EdgeInsets.symmetric(
                        vertical: 48,
                      ),

                      child: Center(
                        child: Column(
                          children: [
                            Text(
                              state.message,
                              textAlign:
                              TextAlign.center,

                              style: TextStyle(
                                fontFamily: 'Manrope',
                                color: context
                                    .nutriTextSecondary,
                              ),
                            ),

                            const SizedBox(height: 12),

                            ElevatedButton(
                              onPressed: () {
                                context
                                    .read<ProgressCubit>()
                                    .load(_period);
                              },
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final loaded =
                  state as ProgressLoaded;

                  // ==============================
                  // Achievements
                  // ==============================

                  final achievements = <Widget>[
                    if (loaded.sevenDayStreak)
                      AchievementBadge(
                        emoji: '🔥',
                        title: l10n.sevenDayStreak,
                      ),

                    if (loaded.hasProteinGoal &&
                        loaded.proteinGoalHit)
                      AchievementBadge(
                        emoji: '💪',
                        title: l10n.proteinGoalHit,
                      ),

                    if (loaded.healthyMealsAchievement)
                      AchievementBadge(
                        emoji: '🥗',
                        title:
                        l10n.healthyMealsAchievement,
                      ),

                    if (loaded.hasCalorieGoal &&
                        loaded.calorieGoalAchieved)
                      AchievementBadge(
                        emoji: '🎯',
                        title:
                        l10n.calorieGoalAchieved,
                      ),
                  ];

                  return _AnimatedContent(
                    key: ValueKey(loaded.period),

                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [
                        // ==============================
                        // Weight progress
                        // ==============================

                        GestureDetector(
                          onTap: () =>
                              _showAddWeightDialog(
                                context,
                              ),

                          child: WeightProgressCard(
                            title: l10n.weightProgress,

                            summaryText:
                            loaded.weightPoints.isEmpty
                                ? '—'
                                : '${numberFormat.format(loaded.weightPoints.first)} '
                                '${l10n.kilograms} → '
                                '${numberFormat.format(loaded.weightPoints.last)} '
                                '${l10n.kilograms}',

                            weights:
                            loaded.weightPoints,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ==============================
                        // Calories chart
                        // ==============================

                        CaloriesBarCard(
                          title: l10n.calories,

                          averageText:
                          l10n.averageCalories(
                            numberFormat.format(
                              loaded.averageCalories,
                            ),
                          ),

                          dayLabels: loaded.barDates
                              .map(
                                (date) =>
                                _barLabel(
                                  date,
                                  locale,
                                ),
                          )
                              .toList(),

                          values: loaded.calorieBars,

                          highlightIndex:
                          loaded.highlightIndex,
                        ),

                        const SizedBox(height: 16),

                        // ==============================
                        // Metric statistics
                        // ==============================

                        Row(
                          children: [
                            Expanded(
                              child: MetricStatCard(
                                label: l10n.protein,

                                value:
                                l10n.averageProtein(
                                  loaded.averageProtein,
                                ),

                                progress:
                                loaded.proteinProgress,

                                progressColor:
                                context.nutriPrimary,

                                hasTarget:
                                loaded.hasProteinGoal,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: MetricStatCard(
                                label: l10n.water,

                                value:
                                '${numberFormat.format(loaded.waterLiters)} '
                                    '${l10n.literUnit}',

                                progress:
                                loaded.waterProgress,

                                progressColor:
                                LightTheme.hydrationBlue,

                                hasTarget:
                                loaded.hasWaterGoal,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: MetricStatCard(
                                label: l10n.activity,

                                value:
                                '${loaded.activeDays}/${loaded.periodDays}',

                                progress:
                                loaded.periodDays > 0
                                    ? loaded.activeDays /
                                    loaded.periodDays
                                    : 0.0,

                                progressColor:
                                LightTheme.accentOrange,

                                hasTarget: true,
                              ),
                            ),
                          ],
                        ),

                        // ==============================
                        // Achievement badges
                        // ==============================

                        if (achievements.isNotEmpty) ...[
                          const SizedBox(height: 16),

                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: achievements,
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==============================
// Animated content
// ==============================

class _AnimatedContent extends StatelessWidget {
  final Widget child;

  const _AnimatedContent({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),

      duration: const Duration(
        milliseconds: 400,
      ),

      curve: Curves.easeOut,

      builder: (context, value, child) {
        return Opacity(
          opacity: value,

          child: Transform.translate(
            offset: Offset(
              0,
              12 * (1 - value),
            ),

            child: child,
          ),
        );
      },

      child: child,
    );
  }
}
