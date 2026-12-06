
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/widgets/nutri_offline_screen.dart';
import 'package:nutrivision/features/ai/presentation/screens/nutri_ai_screen.dart';
import 'package:nutrivision/features/food_analysis/presentation/screens/search_food_screen.dart';
import 'package:nutrivision/features/home/presentation/screens/home_screen.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp({
  required Widget home,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates:
    AppLocalizations.localizationsDelegates,
    supportedLocales:
    AppLocalizations.supportedLocales,
    onGenerateRoute: AppRoutes.onGenerateRoute,
    home: home,
  );
}

void _configureScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();

    SharedPreferences.setMockInitialValues({});

    await PrefsService.init();

    await initServiceLocator(
      useMockFoodData: true,
    );

    // Replace real Firebase Authentication for widget tests.
    await sl.unregister<FirebaseAuth>();

    sl.registerSingleton<FirebaseAuth>(
      MockFirebaseAuth(
        signedIn: false,
      ),
    );

    // Use a guest profile without connecting to Firestore.
    await sl.unregister<ProfileRepository>();

    sl.registerSingleton<ProfileRepository>(
      ProfileRepository.guest(),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'Empty meals state opens food search',
        (tester) async {
      _configureScreen(tester);

      await tester.pumpWidget(
        _buildTestApp(
          home: const HomeScreen(initialMeals: []),
        ),
      );

      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(HomeScreen)),
      );

      expect(
        find.text(l10n.noMeals),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);

      await tester.tap(find.text(l10n.addMeal));
      await tester.pumpAndSettle();

      expect(
        find.byType(SearchFoodScreen),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Planning and offline states render and Retry responds',
        (tester) async {
      _configureScreen(tester);

      await tester.pumpWidget(
        _buildTestApp(
          home: const NutriAiScreen(
            isLoading: true,
          ),
        ),
      );

      // Planning state contains a repeating animation.
      await tester.pump(
        const Duration(milliseconds: 900),
      );

      final l10n = AppLocalizations.of(
        tester.element(find.byType(NutriAiScreen)),
      );

      expect(
        find.textContaining(l10n.aiThinking),
        findsOneWidget,
      );

      expect(
        find.text(l10n.creatingMealPlan),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _buildTestApp(
          home: NutriOfflineScreen(
            checkConnection: () async => false,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text("You're offline"),
        findsOneWidget,
      );

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(
        find.text('Still offline. Please try again.'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Arabic empty meals state renders in RTL and opens search',
        (tester) async {
      _configureScreen(tester);

      await tester.pumpWidget(
        _buildTestApp(
          locale: const Locale('ar'),
          home: const HomeScreen(initialMeals: []),
        ),
      );

      await tester.pumpAndSettle();

      final context = tester.element(
        find.byType(HomeScreen),
      );

      final l10n = AppLocalizations.of(context);

      expect(
        Localizations.localeOf(context).languageCode,
        'ar',
      );

      expect(
        Directionality.of(context),
        TextDirection.rtl,
      );

      expect(
        find.text(l10n.noMeals),
        findsOneWidget,
      );

      expect(
        find.text('No meals yet'),
        findsNothing,
      );

      expect(tester.takeException(), isNull);

      await tester.tap(find.text(l10n.addMeal));
      await tester.pumpAndSettle();

      expect(
        find.byType(SearchFoodScreen),
        findsOneWidget,
      );

      expect(
        find.text(l10n.searchFood),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );
}
