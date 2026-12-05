
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();

    SharedPreferences.setMockInitialValues({});

    await PrefsService.init();

    sl.registerSingleton<FirebaseAuth>(
      MockFirebaseAuth(signedIn: false),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'NutriVision app launches successfully',
        (tester) async {
      await tester.pumpWidget(
        const NutriVisionApp(),
      );

      expect(
        find.text('Nutriai'),
        findsOneWidget,
      );

      expect(
        find.text('Smart Nutrition. Powered by AI.'),
        findsOneWidget,
      );

      await tester.pump(
        const Duration(seconds: 2),
      );

      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );
}
