import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/widgets/nutri_bottom_nav_bar.dart';
import 'package:nutrivision/features/ai/presentation/screens/nutri_ai_screen.dart';
import 'package:nutrivision/features/meal_history/view/meal_history_screen.dart';
import 'package:nutrivision/features/progress/view/progress_screen.dart';
import 'package:nutrivision/features/home/presentation/screens/home_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  NutriNavTab _activeTab = NutriNavTab.home;

  late final List<Widget> _screens = [
    HomeScreen(onSeeAllMeals: () => _onTabSelected(NutriNavTab.meals)),
    const MealHistoryScreen(),
    const NutriAiScreen(),
    const ProgressScreen(),
  ];

  void _onTabSelected(NutriNavTab tab) {
    setState(() {
      _activeTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _activeTab.index,
        children: [
          ..._screens,
          ProfileScreen(isActive: _activeTab == NutriNavTab.profile),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: NutriBottomNavBar(
            activeTab: _activeTab,
            onTabSelected: _onTabSelected,
          ),
        ),
      ),
    );
  }
}
