
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';
import 'package:nutrivision/core/widgets/nutri_reveal.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

enum _NotificationFilter {
  all,
  goals,
  nutriAi,
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  _NotificationFilter _filter =
      _NotificationFilter.all;

  // Localized mock notifications.
  List<_NotificationItem> _localizedItems(
      AppLocalizations l10n,
      ) {
    return [
      _NotificationItem(
        '🔥',
        l10n.notificationStreak,
        l10n.minutesAgo(2),
        _NotificationFilter.goals,
      ),

      _NotificationItem(
        '💪',
        l10n.notificationProteinGoal,
        l10n.hoursAgo(1),
        _NotificationFilter.goals,
      ),

      _NotificationItem(
        '🤖',
        l10n.notificationNewMealPlan,
        l10n.hoursAgo(3),
        _NotificationFilter.nutriAi,
      ),

      _NotificationItem(
        '💧',
        l10n.notificationDrinkWater,
        l10n.hoursAgo(5),
        _NotificationFilter.goals,
      ),

      _NotificationItem(
        '🎯',
        l10n.notificationCalorieGoal,
        l10n.yesterday,
        _NotificationFilter.goals,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final items = _localizedItems(l10n);

    final visibleItems =
    _filter == _NotificationFilter.all
        ? items
        : items
        .where(
          (item) => item.category == _filter,
    )
        .toList();

    final reduceMotion =
        MediaQuery.maybeOf(context)
            ?.disableAnimations ??
            false;

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            18, 30, 18, 24,
          ),
          children: [
            // Header
            NutriReveal(
              child: Row(
                children: [
                  const AppBackButton(),

                  const SizedBox(width: 12),

                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment:
                      AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.notifications,
                        style: TextStyle(
                          color: context.nutriTextPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Notification filters
            NutriReveal(
              start: 0.1,
              child: Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  _FilterChip(
                    label: l10n.all,
                    selected:
                    _filter ==
                        _NotificationFilter.all,
                    onTap: () {
                      setState(() {
                        _filter =
                            _NotificationFilter.all;
                      });
                    },
                  ),

                  _FilterChip(
                    label: l10n.goals,
                    selected:
                    _filter ==
                        _NotificationFilter.goals,
                    onTap: () {
                      setState(() {
                        _filter =
                            _NotificationFilter.goals;
                      });
                    },
                  ),

                  _FilterChip(
                    label: '✦ ${l10n.nutriAI}',
                    selected:
                    _filter ==
                        _NotificationFilter.nutriAi,
                    onTap: () {
                      setState(() {
                        _filter =
                            _NotificationFilter.nutriAi;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Notification list
            NutriReveal(
              start: 0.2,
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Column(
                  key: ValueKey(_filter),
                  children: [
                    for (final item in visibleItems) ...[
                      _NotificationCard(item: item),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem {
  final String emoji;
  final String message;
  final String time;
  final _NotificationFilter category;

  const _NotificationItem(
      this.emoji,
      this.message,
      this.time,
      this.category,
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)
            ?.disableAnimations ??
            false;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : context.nutriSurface,
            border: selected
                ? null
                : Border.all(
              color: context.nutriBorder,
            ),
            borderRadius:
            BorderRadius.circular(22),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius:
            BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 8,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : context.nutriTextPrimary,
                  fontSize: 12,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final _NotificationItem item;

  const _NotificationCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 62,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius:
        BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          // Notification icon
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.category ==
                  _NotificationFilter.nutriAi
                  ? AppColors.aiPurple.withValues(
                alpha: 0.12,
              )
                  : context.nutriIconTint,
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: Text(
              item.emoji,
              style: const TextStyle(
                fontSize: 20,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Message and time
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  item.message,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color:
                    context.nutriTextPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  item.time,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color:
                    context.nutriTextSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
