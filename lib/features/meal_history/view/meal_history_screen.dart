import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/features/meal_history/widgets/meal_timeline.dart';
import 'package:nutrivision/features/meal_history/widgets/period_selector.dart';

class MealHistoryScreen extends StatefulWidget {
  const MealHistoryScreen({super.key});

  @override
  State<MealHistoryScreen> createState() => MealHistoryScreenState();
}

class MealHistoryScreenState extends State<MealHistoryScreen> {
  int selectedTab = 0;
  List<String> periods = ['Today', 'Week', 'Month'];

  double currentKcal = 1500;
  double targetKcal = 2000;

  @override
  Widget build(BuildContext context) {
    double progress = currentKcal / targetKcal;
    if (progress > 1.0) {
      progress = 1.0;
    }
    if (progress < 0.0) {
      progress = 0.0;
    }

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
                child: Icon(
                  Icons.chevron_left,
                  color: LightTheme.primaryText,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Meal History',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PeriodSelectorBar(
              options: periods,
              selectedIndex: selectedTab,
              onChanged: (index) {
                setState(() {
                  selectedTab = index;
                });
              },
            ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Total',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14,
                        color: LightTheme.secondaryText,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '1,550 / 2,200 kcal',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: LightTheme.primaryText,
                      ),
                    ),
                    SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: LightTheme.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          LightTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'TODAY',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: LightTheme.primaryText,
              ),
            ),
            SizedBox(height: 12),
            MealTimelineItem(
              time: '8:15',
              mealType: 'Breakfast',
              mealTitle: 'Oatmeal + Banana',
              calories: '420 kcal',
              protein: '32g protein',
              leadingIcon: Icon(
                Icons.soup_kitchen_outlined,
                color: LightTheme.hydrationBlue,
                size: 28,
              ),
            ),
            MealTimelineItem(
              time: '1:30',
              mealType: 'Lunch',
              mealTitle: 'Grilled Chicken + Rice',
              calories: '650 kcal',
              protein: '55g protein',
              leadingIcon: Icon(
                Icons.set_meal_outlined,
                color: LightTheme.accentOrange,
                size: 28,
              ),
            ),
            MealTimelineItem(
              time: '8:00',
              mealType: 'Dinner',
              mealTitle: 'Tuna Potato Bowl',
              calories: '480 kcal',
              protein: '45g protein',
              showLine: false,
              leadingIcon: Icon(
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