import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_cubit.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';
import 'package:nutrivision/features/meal_tracking/domain/entities/meal_entity.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import '../../../../core/widgets/dev_navigation_hub.dart';
import '../../../meal_tracking/models/meal.dart';
import '../widgets/home_widgets.dart';
import '../widgets/no_meals_state.dart';

/// false = Home keeps using demo data (current behaviour).
/// Flip to true once meals are written to Firestore.
const bool kUseLiveHome = true;
Color _muted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSecondaryText
        : AppColors.secondaryText;

const int kGoalKcal = 2200;
const double kGoalP = 140;
const double kGoalC = 250;
const double kGoalF = 70;
const double kGoalWater = 2.5;

class HomeScreen extends StatelessWidget {
  final VoidCallback? onSeeAllMeals;
  final List<Meal>? initialMeals;

  const HomeScreen({
    super.key,
    this.onSeeAllMeals,
    this.initialMeals,
  });

  @override
  Widget build(BuildContext context) {
    if (initialMeals != null || !kUseLiveHome) {
      return _StaticHome(
        onSeeAllMeals: onSeeAllMeals,
        initialMeals: initialMeals,
      );
    }
    return BlocProvider<HomeCubit>(
      create: (_) => sl<HomeCubit>()..start(),
      child: _LiveHome(onSeeAllMeals: onSeeAllMeals),
    );
  }
}


class _StaticHome extends StatefulWidget {
  final VoidCallback? onSeeAllMeals;
  final List<Meal>? initialMeals;

  const _StaticHome({this.onSeeAllMeals, this.initialMeals});

  @override
  State<_StaticHome> createState() => _StaticHomeState();
}

class _StaticHomeState extends State<_StaticHome> {
  late final List<Meal> meals =
      widget.initialMeals ??
          [
            Meal(
              type: 'Breakfast',
              icon: '🥣',
              name: 'Protein Oatmeal',
              time: '8:15',
              kcal: 420,
              protein: 32,
              carbs: 45,
              fat: 11,
            ),
            Meal(
              type: 'Lunch',
              icon: '🍗',
              name: 'Grilled Chicken Bowl',
              time: '1:30',
              kcal: 650,
              protein: 55,
              carbs: 60,
              fat: 18,
            ),
            Meal(
              type: 'Dinner',
              icon: '🐟',
              name: 'Tuna Potato Bowl',
              time: '8:00',
              kcal: 480,
              protein: 45,
              carbs: 15,
              fat: 13,
            ),
          ];

  double water = 1.6;

  void _addWater() {
    setState(() {
      water = (water + 0.25).clamp(0.0, kGoalWater);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (meals.isEmpty) return const _EmptyHome();
    return _HomeContent(
      meals: meals,
      waterLiters: water,
      onAddWater: _addWater,
      onSeeAllMeals: widget.onSeeAllMeals,
    );
  }
}


class _LiveHome extends StatelessWidget {
  final VoidCallback? onSeeAllMeals;

  const _LiveHome({this.onSeeAllMeals});

  static Meal _toMeal(MealEntity e) => Meal(
    id: e.id,
    type: e.mealType,
    icon: e.emoji,
    name: e.name,
    time: e.timeLabel,
    kcal: e.totalCalories,
    protein: e.exactTotalProtein,
    carbs: e.exactTotalCarbs,
    fat: e.exactTotalFat,
  );

  static void _addWater(BuildContext context, int currentMl) {
    final goalMl = (kGoalWater * 1000).round();
    final room = goalMl - currentMl;
    if (room <= 0) return;
    context.read<HomeCubit>().addWater(room < 250 ? room : 250);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        switch (state.status) {
          case HomeStatus.loading:
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: const Center(child: CircularProgressIndicator()),
            );
          case HomeStatus.error:
            return _HomeError(
              message: state.errorMessage,
              onRetry: () => context.read<HomeCubit>().start(),
            );
          case HomeStatus.empty:
            return const _EmptyHome();
          case HomeStatus.success:
            return _HomeContent(
              meals: state.meals.map(_toMeal).toList(),
              waterLiters: state.waterMl / 1000.0,
              onAddWater: () => _addWater(context, state.waterMl),
              onSeeAllMeals: onSeeAllMeals,
            );
        }
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Shared views
// ---------------------------------------------------------------------------

class _EmptyHome extends StatelessWidget {
  const _EmptyHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: NoMealsState(
          onAddMeal: () => Navigator.pushNamed(
            context,
            AppRoutes.searchFood,
          ),
        ),
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _HomeError({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message ??
                    (arabic ? 'حدث خطأ ما.' : 'Something went wrong.'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: onRetry,
                child: Text(arabic ? 'إعادة المحاولة' : 'Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final List<Meal> meals;
  final double waterLiters;
  final VoidCallback onAddWater;
  final VoidCallback? onSeeAllMeals;

  const _HomeContent({
    required this.meals,
    required this.waterLiters,
    required this.onAddWater,
    this.onSeeAllMeals,
  });

  /// First name from Firebase Auth. Null when signed out or when Firebase
  /// is not initialised (tests), so the greeting just omits the name.
  static String? _userName() {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final name = user?.displayName?.trim();
      if (name != null && name.isNotEmpty) {
        return name.split(RegExp(r'\s+')).first;
      }
      final email = user?.email;
      if (email != null && email.contains('@')) {
        return email.split('@').first;
      }
    } catch (_) {}
    return null;
  }

  String _greeting(bool arabic) {
    final h = DateTime.now().hour;

    if (arabic) {
      if (h < 12) return 'صباح الخير';
      if (h < 18) return 'نهارك سعيد';
      return 'مساء الخير';
    }

    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.textTheme.bodyLarge?.color ?? AppColors.lightText;
    final muted = _muted(context);
    final l10n = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    final name = _userName();
    final greeting = _greeting(arabic);
    final title = name == null
        ? '$greeting 👋'
        : (arabic ? '$greeting، $name 👋' : '$greeting, $name 👋');

    final kcal = meals.fold<int>(0, (a, m) => a + m.kcal);
    final prot = meals.fold<double>(0, (a, m) => a + m.protein);
    final carb = meals.fold<double>(0, (a, m) => a + m.carbs);
    final fat = meals.fold<double>(0, (a, m) => a + m.fat);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: DefaultTextStyle.merge(
          style: TextStyle(color: ink),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          arabic
                              ? 'لنجعل اليوم مليئًا بالإنجازات.'
                              : 'Let’s make today count.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Developer tools: Debug mode only.
                  if (kDebugMode) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DevNavigationHub(),
                          ),
                        );
                      },
                      tooltip: arabic ? 'شاشات المطور' : 'Developer Screens',
                      icon: Icon(
                        Icons.developer_mode_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 18),

              // Calories
              CaloriesCard(kcal: kcal, goal: kGoalKcal),

              const SizedBox(height: 14),

              // Macronutrients
              Row(
                children: [
                  Expanded(
                    child: MacroCard(
                      label: l10n.protein,
                      value: prot,
                      goal: kGoalP,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MacroCard(
                      label: l10n.carbs,
                      value: carb,
                      goal: kGoalC,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MacroCard(
                      label: l10n.fat,
                      value: fat,
                      goal: kGoalF,
                      color: AppColors.hydrationBlue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Today's meals
              Row(
                children: [
                  Expanded(
                    child: Text(
                      arabic ? 'وجبات اليوم' : 'Today’s Meals',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onSeeAllMeals,
                    child: Text(
                      arabic ? 'عرض الكل' : 'See all',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              for (final m in meals) ...[
                MealTile(
                  meal: m,
                  onTap: m.id == null
                      ? null
                      : () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.mealDetails,
                      arguments: MealDetailsArgs(mealId: m.id!),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 4),

              // Hydration
              WaterBar(
                water: waterLiters,
                goal: kGoalWater,
                onTap: onAddWater,
              ),
            ],
          ),
        ),
      ),
    );
  }
}