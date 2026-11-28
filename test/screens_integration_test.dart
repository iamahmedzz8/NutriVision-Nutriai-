import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/theme/dark_theme.dart';
import 'package:nutrivision/core/theme/light_theme.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/features/favorites/domain/entities/favorite_item_entity.dart';
import 'package:nutrivision/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:nutrivision/features/food_analysis/presentation/screens/food_details_screen.dart';
import 'package:nutrivision/features/food_analysis/presentation/screens/search_food_screen.dart';
import 'package:nutrivision/features/meal_tracking/presentation/screens/meal_details_screen.dart';
import 'package:nutrivision/features/recommendations/presentation/screens/recipe_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp({
  required Widget home,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return BlocProvider<ThemeCubit>(
    create: (_) => ThemeCubit(),
    child: MaterialApp(
      theme: LightTheme.theme,
      darkTheme: DarkTheme.theme,
      themeMode: themeMode,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
    await initServiceLocator();
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'Search Food filters, shows empty state, and opens Food Details',
    (tester) async {
      tester.view.physicalSize = const Size(440, 956);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildTestApp(home: const SearchFoodScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Search Food'), findsOneWidget);
      expect(find.text('Popular Categories'), findsOneWidget);
      expect(find.text('Chicken Breast'), findsOneWidget);
      expect(find.text('Boiled Egg'), findsOneWidget);
      expect(find.text('Tuna in Water'), findsOneWidget);

      await tester.tap(find.text('Eggs'));
      await tester.pumpAndSettle();
      expect(find.text('Boiled Egg'), findsOneWidget);
      expect(find.text('Chicken Breast'), findsNothing);

      await tester.enterText(find.byType(TextField), 'NonexistentFood123');
      await tester.pumpAndSettle();
      expect(find.text('No foods found'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Chicken Breast'), findsOneWidget);

      await tester.tap(find.text('Chicken Breast'));
      await tester.pumpAndSettle();
      expect(find.byType(FoodDetailsScreen), findsOneWidget);
      expect(find.text('330'), findsOneWidget);
      expect(find.text('62g'), findsOneWidget);
    },
  );

  testWidgets(
    'Food Details recalculates serving, adds to meal, and syncs favorites',
    (tester) async {
      tester.view.physicalSize = const Size(440, 956);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _buildTestApp(
          home: const FoodDetailsScreen(foodId: 'food_chicken_breast'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chicken Breast'), findsOneWidget);
      expect(find.text('330'), findsOneWidget);
      expect(find.text('200g'), findsOneWidget);

      await tester.tap(find.text('Serving Size'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('100g'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Serving'));
      await tester.pumpAndSettle();
      expect(find.text('165'), findsOneWidget);
      expect(find.text('31g'), findsOneWidget);

      expect(find.text('Added to Favorites'), findsOneWidget);
      await tester.tap(find.text('Added to Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Add to Favorites'), findsOneWidget);

      await tester.tap(find.text('Add to Meal'));
      await tester.pumpAndSettle();
      expect(find.byType(MealDetailsScreen), findsOneWidget);
      expect(find.text('Grilled Chicken Bowl'), findsOneWidget);
    },
  );

  testWidgets('Meal Details keeps live totals consistent when removing items', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp(home: const MealDetailsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Grilled Chicken Bowl'), findsOneWidget);
    expect(find.text('570'), findsOneWidget);
    expect(find.text('Chicken Breast'), findsOneWidget);
    expect(find.text('White Rice'), findsOneWidget);
    expect(find.text('Salad'), findsOneWidget);

    final removeButtons = find.byTooltip('Remove food');
    await tester.tap(removeButtons.first);
    await tester.pumpAndSettle();

    expect(find.text('Chicken Breast'), findsNothing);
    expect(find.text('240'), findsOneWidget);

    await tester.tap(find.text('+ Add food'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchFoodScreen), findsOneWidget);
  });

  testWidgets('Recipe Details syncs Save Recipe with Favorites screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildTestApp(home: const RecipeDetailsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Lemon Herb Chicken Bowl'), findsOneWidget);
    expect(find.text('✦ AI Generated'), findsOneWidget);
    expect(find.text('★ 4.8'), findsOneWidget);
    expect(find.text('480'), findsOneWidget);
    expect(find.text('52g'), findsOneWidget);
    expect(find.text('20m'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);

    await tester.tap(find.text('Save Recipe'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesScreen), findsOneWidget);
    expect(find.text('Lemon Herb Chicken Bowl'), findsOneWidget);
  });

  testWidgets(
    'Favorites switches tabs, removes items, and renders in dark theme',
    (tester) async {
      tester.view.physicalSize = const Size(440, 956);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _buildTestApp(home: const FavoritesScreen(), themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Chicken Breast'), findsOneWidget);

      // Use .first to pick the tab-bar "Recipes"/"Meals"/"Foods" labels
      // rather than any bottom-nav duplicates.
      await tester.tap(find.text('Recipes').first);
      await tester.pumpAndSettle();
      expect(find.text('No saved recipes yet'), findsOneWidget);

      await tester.tap(find.text('Meals').first);
      await tester.pumpAndSettle();
      expect(find.text('Grilled Chicken Bowl'), findsOneWidget);

      await tester.tap(find.text('Foods').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove from favorites').first);
      await tester.pumpAndSettle();
      expect(find.text('Chicken Breast'), findsNothing);
    },
  );

  testWidgets('Favorites opens Food Details directly on tap', (tester) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _buildTestApp(home: const FavoritesScreen(initialTab: FavoriteType.food)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chicken Breast'));
    await tester.pumpAndSettle();
    expect(find.byType(FoodDetailsScreen), findsOneWidget);
  });
}
