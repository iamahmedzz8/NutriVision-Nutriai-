import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/dark_theme.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/features/goals/view/goals_screen.dart';
import 'package:nutrivision/features/meal_history/view/meal_history_screen.dart';
import 'package:nutrivision/features/progress/view/progress_screen.dart';
import 'package:nutrivision/core/widgets/dev_navigation_hub.dart';
import 'package:nutrivision/features/ai/presentation/screens/ai_meal_plan_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/ai_recommendations_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/nutri_ai_screen.dart';

import 'features/home/home_screen.dart';
import 'features/meal_tracking/add_meal_screen.dart';




Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initServiceLocator();
  runApp(const NutriVisionApp());
}

class NutriVisionApp extends StatelessWidget {
  const NutriVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit()..loadTheme(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'NutriVision',
            debugShowCheckedModeBanner: false,
            theme: LightTheme.theme,
            darkTheme: DarkTheme.theme,
            themeMode: themeMode,
            home: GoalsScreen(),
          );
        },
      ),
    );
  }
}
