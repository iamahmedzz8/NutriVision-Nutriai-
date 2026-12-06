import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/services/push_notifications.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.openedNotification});

  final PushNotification? openedNotification;

  @override
  Widget build(BuildContext context) {
    final repository = sl<ProfileRepository>();
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<User?>(
      stream: repository.users,
      initialData: repository.currentUser,
      builder: (context, session) {
        final user = session.data;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.notifications)),
          body: user == null
              ? Center(child: Text(l10n.signInToSeeProfile))
              : StreamBuilder<ProfilePreferences>(
                  key: ValueKey(user.uid),
                  stream: repository.watchPreferences(user),
                  builder: (context, settings) {
                    final notification = openedNotification;
                    final showNotification =
                        notification != null &&
                        notification.belongsTo(user.uid);
                    if (settings.hasError && !showNotification) {
                      return Center(child: Text(l10n.profileLoadError));
                    }
                    final value = settings.data ?? const ProfilePreferences();
                    return ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        if (showNotification) ...[
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.notifications_outlined),
                              title: notification.title == null
                                  ? null
                                  : Text(notification.title!),
                              subtitle: notification.body == null
                                  ? null
                                  : Text(notification.body!),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (settings.hasError)
                          Center(child: Text(l10n.profileLoadError))
                        else ...[
                          Text(l10n.remindersNotScheduled),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            title: Text(l10n.notificationsEnabled),
                            value: value.notificationsEnabled,
                            onChanged: (next) => _update(
                              context,
                              repository,
                              user,
                              'notificationsEnabled',
                              next,
                            ),
                          ),
                          SwitchListTile(
                            title: Text(l10n.mealReminders),
                            value: value.mealRemindersEnabled,
                            onChanged: value.notificationsEnabled
                                ? (next) => _update(
                                    context,
                                    repository,
                                    user,
                                    'mealRemindersEnabled',
                                    next,
                                  )
                                : null,
                          ),
                          SwitchListTile(
                            title: Text(l10n.hydrationReminders),
                            value: value.hydrationRemindersEnabled,
                            onChanged: value.notificationsEnabled
                                ? (next) => _update(
                                    context,
                                    repository,
                                    user,
                                    'hydrationRemindersEnabled',
                                    next,
                                  )
                                : null,
                          ),
                          if (!showNotification) ...[
                            const SizedBox(height: 28),
                            Center(child: Text(l10n.noNotificationsYet)),
                          ],
                        ],
                      ],
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _update(
    BuildContext context,
    ProfileRepository repository,
    User user,
    String field,
    bool value,
  ) async {
    try {
      await repository.updatePreference(user, field, value);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).profileSaveError),
          ),
        );
      }
    }
  }
}
