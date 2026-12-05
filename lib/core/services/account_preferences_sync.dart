
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/localization/locale_cubit.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';

/// Applies stored account preferences when a Firebase session becomes active.
/// Local cubits remain usable when the account document is unavailable offline.
class AccountPreferencesSync extends StatefulWidget {
  const AccountPreferencesSync({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AccountPreferencesSync> createState() =>
      _AccountPreferencesSyncState();
}

class _AccountPreferencesSyncState
    extends State<AccountPreferencesSync> {
  StreamSubscription<User?>? _userSubscription;

  StreamSubscription<ProfilePreferences>?
  _preferencesSubscription;

  int _sessionVersion = 0;

  @override
  void initState() {
    super.initState();

    if (!sl.isRegistered<ProfileRepository>() ||
        Firebase.apps.isEmpty) {
      return;
    }

    final repository = sl<ProfileRepository>();

    _userSubscription = repository.users.listen(
          (user) async {
        if (!mounted) return;

        final version = ++_sessionVersion;

        final previousSubscription =
            _preferencesSubscription;

        _preferencesSubscription = null;

        final themeCubit = context.read<ThemeCubit>();
        final localeCubit = context.read<LocaleCubit>();

        await previousSubscription?.cancel();

        if (!mounted || version != _sessionVersion) {
          return;
        }

        if (user == null) return;

        final previousUid =
            PrefsService.lastPreferenceUserId;

        if (previousUid != null &&
            previousUid != user.uid) {
          await themeCubit.setSystemMode();
        }

        if (!mounted || version != _sessionVersion) {
          return;
        }

        await PrefsService.setLastPreferenceUserId(
          user.uid,
        );

        if (!mounted || version != _sessionVersion) {
          return;
        }

        _preferencesSubscription = repository
            .watchPreferences(user)
            .listen(
              (preferences) {
            if (!mounted ||
                version != _sessionVersion ||
                themeCubit.isClosed ||
                localeCubit.isClosed) {
              return;
            }

            final language = preferences.language;

            if (language != null &&
                (language == 'en' || language == 'ar')) {
              if (localeCubit.state.languageCode !=
                  language) {
                unawaited(
                  localeCubit.changeLanguage(language),
                );
              }
            }

            final theme = preferences.themeMode;

            if (theme == 'dark' &&
                themeCubit.state != ThemeMode.dark) {
              unawaited(themeCubit.setDarkMode());
            } else if (theme == 'light' &&
                themeCubit.state != ThemeMode.light) {
              unawaited(themeCubit.setLightMode());
            } else if (theme == 'system' &&
                themeCubit.state != ThemeMode.system) {
              unawaited(themeCubit.setSystemMode());
            }
          },
          onError: (
              Object error,
              StackTrace stackTrace,
              ) {
            // Keep the locally selected appearance
            // when remote settings fail.
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _sessionVersion++;

    _userSubscription?.cancel();
    _preferencesSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
