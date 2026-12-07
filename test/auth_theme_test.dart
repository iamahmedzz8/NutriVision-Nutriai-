
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/dark_theme.dart';
import 'package:nutrivision/core/theme/light_theme.dart';

import 'package:nutrivision/features/auth/domain/repositories/auth_repository.dart';
import 'package:nutrivision/features/auth/presentation/cubit/auth_cubit.dart';

import 'package:nutrivision/features/auth/widgets/auth_back_button.dart';
import 'package:nutrivision/features/auth/widgets/auth_footer.dart';
import 'package:nutrivision/features/auth/widgets/google_button.dart';

import 'package:nutrivision/l10n/app_localizations.dart';

class _TestAuthRepository implements AuthRepository {
  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    throw UnsupportedError(
      'Authentication is not expected in theme tests.',
    );
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    throw UnsupportedError(
      'Authentication is not expected in theme tests.',
    );
  }
}

void main() {
  testWidgets(
    'auth controls use dark theme colors',
        (tester) async {
      await _expectAuthControlColors(
        tester,
        theme: DarkTheme.theme,
        surface: AppColors.darkSurface,
        text: AppColors.darkText,
        border: AppColors.darkBorder,
        primary: AppColors.primaryLight,
      );
    },
  );

  testWidgets(
    'auth controls use light theme colors',
        (tester) async {
      await _expectAuthControlColors(
        tester,
        theme: LightTheme.theme,
        surface: AppColors.lightSurface,
        text: AppColors.figmaTextPrimary,
        border: AppColors.figmaBorder,
        primary: AppColors.primary,
      );
    },
  );
}

Future<void> _expectAuthControlColors(
    WidgetTester tester, {
      required ThemeData theme,
      required Color surface,
      required Color text,
      required Color border,
      required Color primary,
    }) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      localizationsDelegates:
      AppLocalizations.localizationsDelegates,
      supportedLocales:
      AppLocalizations.supportedLocales,
      home: BlocProvider<AuthCubit>(
        create: (_) => AuthCubit(
          _TestAuthRepository(),
        ),
        child: Scaffold(
          body: Column(
            children: [
              const AuthBackButton(),
              const GoogleButton(),
              AuthFooter(
                question: 'Question',
                actionText: 'Action',
                onActionTap: _noOp,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  final backButton = find.byType(AuthBackButton);

  final container = tester.widget<Container>(
    find.descendant(
      of: backButton,
      matching: find.byType(Container),
    ),
  );

  final decoration =
  container.decoration! as BoxDecoration;

  expect(decoration.color, surface);
  expect(decoration.border!.top.color, border);

  final icon = tester.widget<Icon>(
    find.descendant(
      of: backButton,
      matching: find.byType(Icon),
    ),
  );

  expect(icon.color, text);

  final googleButton = tester.widget<OutlinedButton>(
    find.byType(OutlinedButton),
  );

  final buttonStyle = googleButton.style!;

  expect(
    buttonStyle.backgroundColor?.resolve({}),
    surface,
  );

  expect(
    buttonStyle.foregroundColor?.resolve({}),
    text,
  );

  expect(
    buttonStyle.side?.resolve({})?.color,
    border,
  );

  final action = tester.widget<Text>(
    find.text('Action'),
  );

  expect(action.style?.color, primary);

  expect(tester.takeException(), isNull);
}

void _noOp() {}
