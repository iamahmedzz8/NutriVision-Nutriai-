import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/dark_theme.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';
import 'package:nutrivision/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class _TestUser extends Fake implements User {
  @override
  String get uid => 'test-user';

  @override
  String? get email => 'asmaa@example.com';
}

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton<ProfileRepository>(ProfileRepository.guest());
  });

  tearDown(() async => sl.reset());

  testWidgets('edit profile fields are spaced and legible in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: DarkTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditProfileScreen(
          user: _TestUser(),
          initialProfile: const UserProfile(
            uid: 'test-user',
            name: 'Asmaa',
            email: 'asmaa@example.com',
            dietaryPreferences: ['Vegetarian'],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .toList();
    final decorations = tester
        .widgetList<InputDecorator>(find.byType(InputDecorator))
        .toList();
    expect(fields, hasLength(3));
    expect(decorations, hasLength(3));
    expect(
      decorations.every(
        (decoration) =>
            decoration.decoration.floatingLabelBehavior ==
            FloatingLabelBehavior.always,
      ),
      isTrue,
    );
    expect(fields[1].enabled, isTrue);
    final emailInput = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextFormField).at(1),
        matching: find.byType(EditableText),
      ),
    );
    expect(emailInput.readOnly, isTrue);
    expect(decorations[2].decoration.alignLabelWithHint, isTrue);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == 16,
      ),
      findsNWidgets(2),
    );

    final saveButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(
      saveButton.style?.backgroundColor?.resolve({}),
      AppColors.primaryLight,
    );
    expect(
      saveButton.style?.foregroundColor?.resolve({}),
      AppColors.darkBackground,
    );
    expect(tester.takeException(), isNull);
  });
}
