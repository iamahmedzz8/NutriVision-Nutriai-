import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/widgets/nutri_offline_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/nutri_ai_screen.dart';
import 'package:nutrivision/features/food_analysis/presentation/screens/search_food_screen.dart';
import 'package:nutrivision/features/home/presentation/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await initServiceLocator();
  });
  tearDown(() async => sl.reset());

  testWidgets('Empty meals state opens food search', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const HomeScreen(initialMeals: []),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No meals yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Add a Meal'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchFoodScreen), findsOneWidget);
  });

  testWidgets('Planning and offline states render and Retry responds', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: NutriAiScreen(isLoading: true)),
    );
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('✦ NutriAI is thinking...'), findsOneWidget);
    expect(
      find.text('Creating your personalized meal plan...'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(home: NutriOfflineScreen(checkConnection: () async => false)),
    );
    await tester.pumpAndSettle();
    expect(find.text("You're offline"), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Still offline. Please try again.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
