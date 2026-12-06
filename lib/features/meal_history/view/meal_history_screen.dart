
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/food_image_widget.dart';
import 'package:nutrivision/features/meal_history/cubit/history_cubit.dart';
import 'package:nutrivision/features/meal_history/cubit/history_state.dart';
import 'package:nutrivision/features/meal_history/widgets/meal_timeline.dart';
import 'package:nutrivision/features/meal_history/widgets/period_selector.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class MealHistoryScreen extends StatelessWidget {
  const MealHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      sl<HistoryCubit>()..load(HistoryPeriod.today),
      child: const _MealHistoryView(),
    );
  }
}

class _MealHistoryView extends StatefulWidget {
  const _MealHistoryView();

  @override
  State<_MealHistoryView> createState() =>
      _MealHistoryViewState();
}

class _MealHistoryViewState
    extends State<_MealHistoryView> {
  int selectedTab = 0;

  HistoryPeriod get _period =>
      HistoryPeriod.values[selectedTab];

  String _mealTime(MealEntity meal) {
    if (meal.timeLabel.trim().isNotEmpty) {
      return meal.timeLabel;
    }

    final loggedAt = meal.loggedAt;

    if (loggedAt == null) {
      return '';
    }

    return DateFormat.Hm().format(
      loggedAt.toLocal(),
    );
  }

  String _mealEmoji(MealEntity meal) {
    return switch (meal.mealType) {
      'Breakfast' => '🥣',
      'Lunch' => '🍗',
      'Dinner' => '🍽️',
      _ => '🍎',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final locale =
    Localizations.localeOf(context);

    final arabic =
        locale.languageCode == 'ar';

    final numberFormat =
    NumberFormat.decimalPattern(locale.toString());

    final periods = [
      l10n.today,
      l10n.week,
      l10n.month,
    ];

    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: context.nutriBackground,

      // ==============================
      // App bar
      // ==============================

      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: canPop
            ? Padding(
          padding:
          const EdgeInsetsDirectional.only(
            start: 16,
          ),
          child: Center(
            child: InkWell(
              onTap: () {
                Navigator.maybePop(context);
              },
              borderRadius:
              BorderRadius.circular(14),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.nutriSurface,
                  borderRadius:
                  BorderRadius.circular(14),
                  border: Border.all(
                    color: context.nutriBorder,
                  ),
                ),
                child: Icon(
                  arabic
                      ? Icons.chevron_right
                      : Icons.chevron_left,
                  color: context.nutriTextPrimary,
                ),
              ),
            ),
          ),
        )
            : null,
        title: Text(
          l10n.mealHistory,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: context.nutriTextPrimary,
          ),
        ),
      ),

      // ==============================
      // Screen content
      // ==============================

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          24,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            PeriodSelectorBar(
              options: periods,
              selectedIndex: selectedTab,
              onChanged: (index) {
                setState(() {
                  selectedTab = index;
                });

                context.read<HistoryCubit>().load(
                  _period,
                );
              },
            ),

            const SizedBox(height: 16),

            BlocBuilder<HistoryCubit, HistoryState>(
              builder: (context, state) {
                // ==============================
                // Loading
                // ==============================

                if (state is HistoryLoading ||
                    state is HistoryInitial) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 48,
                    ),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // ==============================
                // Error
                // ==============================

                if (state is HistoryError) {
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
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              color:
                              context.nutriTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              context
                                  .read<HistoryCubit>()
                                  .load(_period);
                            },
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // ==============================
                // Loaded
                // ==============================

                final loaded = state as HistoryLoaded;

                final hasTarget =
                    loaded.targetCalories > 0;

                final progress = hasTarget
                    ? (
                    loaded.totalCalories /
                        loaded.targetCalories
                ).clamp(0.0, 1.0).toDouble()
                    : 0.0;

                return Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    // ==============================
                    // Calories summary
                    // ==============================

                    Card(
                      child: Padding(
                        padding:
                        const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              loaded.period ==
                                  HistoryPeriod.today
                                  ? l10n.dailyTotal
                                  : (
                                  arabic
                                      ? 'إجمالي الفترة'
                                      : 'Period Total'
                              ),
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 14,
                                color: context
                                    .nutriTextSecondary,
                              ),
                            ),

                            const SizedBox(height: 6),

                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment:
                              AlignmentDirectional
                                  .centerStart,
                              child: Text(
                                hasTarget
                                    ? l10n.calorieProgress(
                                  numberFormat.format(
                                    loaded.totalCalories,
                                  ),
                                  numberFormat.format(
                                    loaded.targetCalories,
                                  ),
                                )
                                    : '${numberFormat.format(loaded.totalCalories)} ${l10n.kcalUnit}',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 26,
                                  fontWeight:
                                  FontWeight.bold,
                                  color: context
                                      .nutriTextPrimary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            if (hasTarget)
                              ClipRRect(
                                borderRadius:
                                BorderRadius.circular(8),
                                child:
                                TweenAnimationBuilder<double>(
                                  tween: Tween(
                                    begin: 0,
                                    end: progress,
                                  ),
                                  duration: const Duration(
                                    milliseconds: 600,
                                  ),
                                  curve: Curves.easeOut,
                                  builder: (
                                      context,
                                      value,
                                      child,
                                      ) {
                                    return LinearProgressIndicator(
                                      value: value,
                                      minHeight: 8,
                                      backgroundColor:
                                      context.nutriBorder,
                                      valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                        context.nutriPrimary,
                                      ),
                                    );
                                  },
                                ),
                              )
                            else
                              Text(
                                arabic
                                    ? 'لم يتم تحديد هدف للسعرات الحرارية.'
                                    : 'No calorie target set.',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 13,
                                  color: context
                                      .nutriTextSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ==============================
                    // Meal timeline
                    // ==============================

                    Text(
                      periods[selectedTab].toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing:
                        arabic ? 0 : 0.8,
                        color: context.nutriTextPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (loaded.meals.isEmpty)
                      Padding(
                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 32,
                        ),
                        child: Center(
                          child: Text(
                            l10n.noMeals,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              color:
                              context.nutriTextSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      ...loaded.meals
                          .asMap()
                          .entries
                          .map((entry) {
                        final meal = entry.value;

                        return _AnimatedMealItem(
                          key: ValueKey(
                            '${loaded.period}-${meal.id}',
                          ),
                          index: entry.key,
                          child: MealTimelineItem(
                            time: _mealTime(meal),
                            mealType: meal.mealType,
                            mealTitle: meal.name,
                            calories: l10n.calorieAmount(
                              meal.totalCalories,
                            ),
                            protein: l10n.proteinAmount(
                              meal.totalProtein,
                            ),
                            leadingIcon: FoodImageWidget(
                              emoji: _mealEmoji(meal),
                              width: 54,
                              height: 54,
                              borderRadius: 14,
                              emojiSize: 26,
                              backgroundColor:
                              context.nutriIconTint,
                            ),
                            showLine:
                            entry.key !=
                                loaded.meals.length - 1,
                          ),
                        );
                      }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==============================
// Animated meal item
// ==============================

class _AnimatedMealItem extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedMealItem({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 350 + index * 60,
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
