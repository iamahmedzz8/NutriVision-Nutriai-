import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('NutriVision app launches successfully', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await PrefsService.init();

    await tester.pumpWidget(const NutriVisionApp());

    expect(find.text('Nutriai'), findsOneWidget);
    expect(find.text('Smart Nutrition. Powered by AI.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });
}
