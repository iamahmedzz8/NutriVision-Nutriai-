
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/core/theme/light_theme.dart';

import 'package:nutrivision/features/auth/domain/failures/auth_failure.dart';
import 'package:nutrivision/features/auth/domain/repositories/auth_repository.dart';
import 'package:nutrivision/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:nutrivision/features/auth/presentation/cubit/auth_state.dart';
import 'package:nutrivision/features/auth/widgets/google_button.dart';

import 'package:nutrivision/l10n/app_localizations.dart';

class _ControlledAuthRepository
    implements AuthRepository {
  int signInCalls = 0;
  int signUpCalls = 0;

  final signInCompleter = Completer<void>();
  final signUpCompleter = Completer<void>();

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) {
    signInCalls++;
    return signInCompleter.future;
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    signUpCalls++;
    return signUpCompleter.future;
  }
}

void main() {
  late _ControlledAuthRepository repository;
  late AuthCubit cubit;

  setUp(() {
    repository = _ControlledAuthRepository();
    cubit = AuthCubit(repository);
  });

  tearDown(() async {
    if (!cubit.isClosed) {
      await cubit.close();
    }
  });

  Future<void> signIn() {
    return cubit.signIn(
      email: 'test@example.com',
      password: 'TestPassword123',
    );
  }

  Future<void> signUp() {
    return cubit.signUp(
      fullName: 'Test User',
      email: 'test@example.com',
      password: 'TestPassword123',
    );
  }

  group('Authentication concurrency', () {
    test(
      'Google loading blocks email sign in',
          () async {
        final google = Completer<bool>();

        final pending = cubit.signInWithGoogle(
              () => google.future,
        );

        expect(cubit.state.isLoading, isTrue);
        expect(cubit.state.isGoogleLoading, isTrue);
        expect(cubit.state.isEmailLoading, isFalse);

        await signIn();

        expect(repository.signInCalls, 0);

        google.complete(true);
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
        expect(cubit.state.isLoading, isFalse);
      },
    );

    test(
      'Google loading blocks email sign up',
          () async {
        final google = Completer<bool>();

        final pending = cubit.signInWithGoogle(
              () => google.future,
        );

        await signUp();

        expect(repository.signUpCalls, 0);
        expect(cubit.state.isGoogleLoading, isTrue);

        google.complete(true);
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Email sign in blocks Google authentication',
          () async {
        int googleCalls = 0;

        final pending = signIn();

        expect(cubit.state.isEmailLoading, isTrue);
        expect(cubit.state.isGoogleLoading, isFalse);

        await cubit.signInWithGoogle(() async {
          googleCalls++;
          return true;
        });

        expect(googleCalls, 0);
        expect(repository.signInCalls, 1);

        repository.signInCompleter.complete();
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Email sign up blocks Google authentication',
          () async {
        int googleCalls = 0;

        final pending = signUp();

        await cubit.signInWithGoogle(() async {
          googleCalls++;
          return true;
        });

        expect(googleCalls, 0);
        expect(repository.signUpCalls, 1);

        repository.signUpCompleter.complete();
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Repeated Google taps start only one operation',
          () async {
        final google = Completer<bool>();
        int googleCalls = 0;

        final pending = cubit.signInWithGoogle(() {
          googleCalls++;
          return google.future;
        });

        await cubit.signInWithGoogle(() async {
          googleCalls++;
          return true;
        });

        expect(googleCalls, 1);

        google.complete(true);
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Repeated email sign in starts only one operation',
          () async {
        final pending = signIn();

        await signIn();

        expect(repository.signInCalls, 1);

        repository.signInCompleter.complete();
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Repeated sign up starts only one operation',
          () async {
        final pending = signUp();

        await signUp();

        expect(repository.signUpCalls, 1);

        repository.signUpCompleter.complete();
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Google cancellation resets loading and allows email sign in',
          () async {
        await cubit.signInWithGoogle(
              () async => false,
        );

        expect(
          cubit.state.status,
          AuthStatus.initial,
        );
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.failure, isNull);
        expect(cubit.state.operation, isNull);

        final pending = signIn();

        expect(repository.signInCalls, 1);
        expect(cubit.state.isEmailLoading, isTrue);

        repository.signInCompleter.complete();
        await pending;

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
      },
    );

    test(
      'Google exception releases loading and reports failure',
          () async {
        await cubit.signInWithGoogle(() async {
          throw StateError(
            'Simulated Google authentication error',
          );
        });

        expect(
          cubit.state.status,
          AuthStatus.failure,
        );

        expect(
          cubit.state.failure,
          AuthFailureType.unknown,
        );

        expect(cubit.state.isLoading, isFalse);
      },
    );

    test(
      'Google authentication can be retried after failure',
          () async {
        await cubit.signInWithGoogle(() async {
          throw StateError('First attempt failed');
        });

        expect(
          cubit.state.status,
          AuthStatus.failure,
        );

        await cubit.signInWithGoogle(
              () async => true,
        );

        expect(
          cubit.state.status,
          AuthStatus.success,
        );
        expect(cubit.state.failure, isNull);
      },
    );

    test(
      'Closing cubit during Google loading is safe',
          () async {
        final google = Completer<bool>();

        final pending = cubit.signInWithGoogle(
              () => google.future,
        );

        await cubit.close();

        google.complete(true);

        await expectLater(pending, completes);
      },
    );

    test(
      'Closed cubit does not start authentication',
          () async {
        await cubit.close();

        int googleCalls = 0;

        await cubit.signInWithGoogle(() async {
          googleCalls++;
          return true;
        });

        await signIn();
        await signUp();

        expect(googleCalls, 0);
        expect(repository.signInCalls, 0);
        expect(repository.signUpCalls, 0);
      },
    );
  });

  group('Google button loading UI', () {
    Future<void> pumpGoogleButton(
        WidgetTester tester,
        ) async {
      await cubit.close();
      repository = _ControlledAuthRepository();
      cubit = AuthCubit(repository);
      await tester.pumpWidget(
        MaterialApp(
          theme: LightTheme.theme,
          localizationsDelegates:
          AppLocalizations.localizationsDelegates,
          supportedLocales:
          AppLocalizations.supportedLocales,
          home: BlocProvider<AuthCubit>.value(
            value: cubit,
            child: const Scaffold(
              body: GoogleButton(),
            ),
          ),
        ),
      );

      await tester.pump();
    }

    testWidgets(
      'Google button is disabled during email loading',
          (tester) async {
        await pumpGoogleButton(tester);

        final pending = signIn();

        expect(cubit.state.isEmailLoading, isTrue);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final button = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );

        expect(button.onPressed, isNull);

        expect(
          find.byType(CircularProgressIndicator),
          findsNothing,
        );

        repository.signInCompleter.complete();

        await tester.pump();
        await pending;
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Google button shows loading during Google authentication',
          (tester) async {
        await pumpGoogleButton(tester);

        final google = Completer<bool>();

        final pending = cubit.signInWithGoogle(
              () => google.future,
        );

        expect(cubit.state.isGoogleLoading, isTrue);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final button = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );

        expect(button.onPressed, isNull);

        expect(
          find.byType(CircularProgressIndicator),
          findsOneWidget,
        );

        google.complete(false);

        await tester.pump();
        await pending;
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Google button becomes enabled after cancellation',
          (tester) async {
        await pumpGoogleButton(tester);

        final google = Completer<bool>();

        final pending = cubit.signInWithGoogle(
              () => google.future,
        );

        await tester.pump();

        google.complete(false);

        await tester.pump();
        await pending;
        await tester.pumpAndSettle();

        final button = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );

        expect(button.onPressed, isNotNull);

        expect(
          find.byType(CircularProgressIndicator),
          findsNothing,
        );

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Google button becomes enabled after failure',
          (tester) async {
        await pumpGoogleButton(tester);

        final google = Completer<bool>();

        final pending = cubit.signInWithGoogle(
              () => google.future,
        );

        await tester.pump();

        google.completeError(
          StateError('Simulated authentication failure'),
        );

        await tester.pump();
        await pending;
        await tester.pumpAndSettle();

        final button = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );

        expect(button.onPressed, isNotNull);

        expect(
          find.byType(CircularProgressIndicator),
          findsNothing,
        );

        expect(tester.takeException(), isNull);
      },
    );
  });
}
