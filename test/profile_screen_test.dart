import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:nutrivision/features/goals/view/goals_screen.dart';
import 'package:nutrivision/features/home/presentation/screens/main_navigation_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/profile_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/settings_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/notifications_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
    await initServiceLocator();
  });

  tearDown(() async => sl.reset());

  testWidgets(
    'Profile tab shows the design content and opens available pages',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(),
          child: MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: const MainNavigationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Ahmed'), findsOneWidget);
      expect(find.text('1,980'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Nutrition Goals'));
      await tester.pumpAndSettle();
      expect(find.byType(GoalsScreen), findsOneWidget);
      Navigator.pop(tester.element(find.byType(GoalsScreen)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesScreen), findsOneWidget);
      Navigator.pop(tester.element(find.byType(FavoritesScreen)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      expect(PrefsService.language, 'ar');
      expect(find.text('العربية'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.tap(find.text('Dark Mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('On'));
      await tester.pumpAndSettle();
      expect(PrefsService.themeMode, 'dark');

      await tester.tap(find.text('Units'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('lb · in'));
      await tester.pumpAndSettle();
      expect(PrefsService.units, 'imperial');

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.text("You're on a 7-day streak!"), findsOneWidget);
      await tester.tap(find.text('✦ NutriAI'));
      await tester.pumpAndSettle();
      expect(
        find.text('NutriAI created a new meal plan for you.'),
        findsOneWidget,
      );
      expect(find.text("You're on a 7-day streak!"), findsNothing);
    },
  );
}
