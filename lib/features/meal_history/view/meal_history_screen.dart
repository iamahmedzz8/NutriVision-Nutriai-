
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/meal_history/widgets/meal_timeline.dart';
import 'package:nutrivision/features/meal_history/widgets/period_selector.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class MealHistoryScreen extends StatefulWidget {
  const MealHistoryScreen({super.key});

  @override
  State<MealHistoryScreen> createState() =>
      MealHistoryScreenState();
}

class MealHistoryScreenState
    extends State<MealHistoryScreen> {
  int selectedTab = 0;

  double currentKcal = 1550;
  double targetKcal = 2200;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final locale = Localizations.localeOf(context);
    final arabic = locale.languageCode == 'ar';

    final numberFormat = NumberFormat.decimalPattern(
      locale.toString(),
    );

    final periods = [
      l10n.today,
      l10n.week,
      l10n.month,
    ];

    final progress = targetKcal > 0
        ? (currentKcal / targetKcal)
        .clamp(0.0, 1.0)
        .toDouble()
        : 0.0;

    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: context.nutriBackground,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 64,

        leading: canPop
            ? Padding(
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16, 12, 16, 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period selector
            PeriodSelectorBar(
              options: periods,
              selectedIndex: selectedTab,
              onChanged: (index) {
                setState(() {
                  selectedTab = index;
                });
              },
            ),

            const SizedBox(height: 16),

            // Daily calorie summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dailyTotal,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14,
                        color: context.nutriTextSecondary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment:
                      AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.calorieProgress(
                          numberFormat.format(currentKcal),
                          numberFormat.format(targetKcal),
                        ),
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: context.nutriTextPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: context.nutriBorder,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(
                          context.nutriPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Today heading
            Text(
              l10n.today.toUpperCase(),
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: arabic ? 0 : 0.8,
                color: context.nutriTextPrimary,
              ),
            ),

            const SizedBox(height: 12),

            // Breakfast
            MealTimelineItem(
              time: '8:15',
              mealType: l10n.breakfast,
              mealTitle: l10n.oatmealBanana,
              calories: l10n.calorieAmount(420),
              protein: l10n.proteinAmount(32),
              leadingIcon: const Icon(
                Icons.soup_kitchen_outlined,
                color: LightTheme.hydrationBlue,
                size: 28,
              ),
            ),

            // Lunch
            MealTimelineItem(
              time: '1:30',
              mealType: l10n.lunch,
              mealTitle: l10n.grilledChickenRice,
              calories: l10n.calorieAmount(650),
              protein: l10n.proteinAmount(55),
              leadingIcon: const Icon(
                Icons.set_meal_outlined,
                color: LightTheme.accentOrange,
                size: 28,
              ),
            ),

            // Dinner
            MealTimelineItem(
              time: '8:00',
              mealType: l10n.dinner,
              mealTitle: l10n.tunaPotatoBowl,
              calories: l10n.calorieAmount(480),
              protein: l10n.proteinAmount(45),
              showLine: false,
              leadingIcon: const Icon(
                Icons.phishing_outlined,
                color: LightTheme.hydrationBlue,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
