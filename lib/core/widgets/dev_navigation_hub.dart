import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/core/widgets/food_emoji_badge.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/core/widgets/nutri_offline_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/ai_meal_plan_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/ai_recommendations_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/nutri_ai_screen.dart';
import 'package:nutrivision/features/auth/presentation/screens/forget_password_screen.dart';
import 'package:nutrivision/features/auth/presentation/screens/login_screen.dart';
import 'package:nutrivision/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:nutrivision/features/goals/view/goals_screen.dart';
import 'package:nutrivision/features/home/presentation/screens/main_navigation_screen.dart';
import 'package:nutrivision/features/home/presentation/screens/home_screen.dart';
import 'package:nutrivision/features/language/presentation/screens/language.dart';
import 'package:nutrivision/features/meal_history/view/meal_history_screen.dart';
import 'package:nutrivision/features/meal_tracking/presentation/screens/add_meal_screen.dart';
import 'package:nutrivision/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/features/progress/view/progress_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/notifications_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/settings_screen.dart';

class _DevDestination {
  final String section;
  final String emoji;
  final String title;
  final String subtitle;
  final Widget? screen;
  final String? route;

  const _DevDestination({
    required this.section,
    required this.emoji,
    required this.title,
    required this.subtitle,
    this.screen,
    this.route,
  });
}

class DevNavigationHub extends StatelessWidget {
  const DevNavigationHub({super.key});

  @override
  Widget build(BuildContext context) {
    final destinations = <_DevDestination>[
      _DevDestination(
        section: 'Main App',
        emoji: '🏠',
        title: 'Main Navigation',
        subtitle: 'Home, Meals, NutriAI, Progress and Profile',
        screen: const MainNavigationScreen(),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '⚙️',
        title: 'Settings',
        subtitle: 'Account and app preferences',
        screen: const SettingsScreen(),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '🔔',
        title: 'Notifications',
        subtitle: 'Goal and NutriAI updates',
        screen: const NotificationsScreen(),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '🍽️',
        title: 'No Meals State',
        subtitle: 'Preview the empty meal view',
        screen: const HomeScreen(initialMeals: []),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '📡',
        title: 'Offline State',
        subtitle: 'Preview the connection error view',
        screen: const NutriOfflineScreen(),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '🥗',
        title: 'Meal History',
        subtitle: 'Browse your tracked meals',
        screen: const MealHistoryScreen(),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '🎯',
        title: 'Goals',
        subtitle: 'Daily calories, protein, water and weight goals',
        screen: const GoalsScreen(),
      ),
      _DevDestination(
        section: 'Main App',
        emoji: '📈',
        title: 'Progress',
        subtitle: 'Track your nutrition progress',
        screen: const ProgressScreen(),
      ),
      _DevDestination(
        section: 'AI',
        emoji: '✨',
        title: 'NutriAI',
        subtitle: 'Nutrition assistant chat',
        screen: const NutriAiScreen(),
      ),
      _DevDestination(
        section: 'AI',
        emoji: '⏳',
        title: 'NutriAI Loading State',
        subtitle: 'Preview the meal plan skeleton',
        screen: const NutriAiScreen(isLoading: true),
      ),
      _DevDestination(
        section: 'AI',
        emoji: '🤖',
        title: 'AI Recommendations',
        subtitle: 'Explore suggested meals',
        screen: const AiRecommendationsScreen(),
      ),
      _DevDestination(
        section: 'AI',
        emoji: '📋',
        title: 'AI Meal Plan',
        subtitle: 'View your generated meal plan',
        screen: const AiMealPlanScreen(),
      ),
      _DevDestination(
        section: 'Food',
        emoji: '🔍',
        title: 'Search Food',
        subtitle: 'Search foods and explore categories',
        route: AppRoutes.searchFood,
      ),
      _DevDestination(
        section: 'Food',
        emoji: '🍗',
        title: 'Food Details',
        subtitle: 'Macros, serving size and favorites',
        route: AppRoutes.foodDetails,
      ),
      _DevDestination(
        section: 'Food',
        emoji: '🥘',
        title: 'Meal Details',
        subtitle: 'Meal items and nutrition totals',
        route: AppRoutes.mealDetails,
      ),
      _DevDestination(
        section: 'Food',
        emoji: '➕',
        title: 'Add Meal',
        subtitle: 'Add food items to a meal',
        screen: const AddMealScreen(),
      ),
      _DevDestination(
        section: 'Recipes & Favorites',
        emoji: '🍽️',
        title: 'Recipe Details',
        subtitle: 'Ingredients and preparation steps',
        route: AppRoutes.recipeDetails,
      ),
      _DevDestination(
        section: 'Recipes & Favorites',
        emoji: '♥',
        title: 'Favorites',
        subtitle: 'Saved foods, recipes and meals',
        route: AppRoutes.favorites,
      ),
      _DevDestination(
        section: 'Authentication',
        emoji: '🔐',
        title: 'Login',
        subtitle: 'Sign in screen',
        screen: const LoginScreen(),
      ),
      _DevDestination(
        section: 'Authentication',
        emoji: '📝',
        title: 'Sign Up',
        subtitle: 'Create a new account',
        screen: const SignUpScreen(),
      ),
      _DevDestination(
        section: 'Authentication',
        emoji: '🔑',
        title: 'Forgot Password',
        subtitle: 'Password recovery screen',
        screen: const ForgotPasswordScreen(),
      ),
      _DevDestination(
        section: 'Onboarding',
        emoji: '🌍',
        title: 'Language Selection',
        subtitle: 'Choose your preferred language',
        screen: const LanguageScreen(),
      ),
      _DevDestination(
        section: 'Onboarding',
        emoji: '👋',
        title: 'Onboarding',
        subtitle: 'Start the three introductory pages',
        screen: const OnboardingScreen(),
      ),
      _DevDestination(
        section: 'Onboarding',
        emoji: '⚙️',
        title: 'Personalization',
        subtitle: 'Set up your personal nutrition profile',
        screen: const PersonalizationScreen(),
      ),
    ];

    final sections = <String>[
      'Main App',
      'AI',
      'Food',
      'Recipes & Favorites',
      'Authentication',
      'Onboarding',
    ];

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NutriVision',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: context.nutriTextPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                  tooltip: 'Toggle Light/Dark theme',
                  icon: Icon(
                    context.isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Implemented Screens',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.nutriTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            for (final section in sections) ...[
              Text(
                section,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: context.nutriTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...destinations
                  .where((destination) => destination.section == section)
                  .map(
                    (destination) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NutriCard(
                        padding: const EdgeInsets.all(12),
                        onTap: () {
                          final screen = destination.screen;

                          if (screen != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => screen),
                            );
                          } else {
                            Navigator.pushNamed(context, destination.route!);
                          }
                        },
                        child: Row(
                          children: [
                            FoodEmojiBadge(emoji: destination.emoji),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    destination.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: context.nutriTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    destination.subtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.nutriTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: context.nutriTextSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
