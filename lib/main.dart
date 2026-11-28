import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/dark_theme.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/features/goals/view/goals_screen.dart';
import 'package:nutrivision/features/meal_history/view/meal_history_screen.dart';
import 'package:nutrivision/features/progress/view/progress_screen.dart';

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
