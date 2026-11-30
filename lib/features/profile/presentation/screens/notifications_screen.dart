import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';

enum _NotificationFilter { all, goals, nutriAi }

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;

  static const _items = [
    _NotificationItem(
      '🔥',
      "You're on a 7-day streak!",
      '2m ago',
      _NotificationFilter.goals,
    ),
    _NotificationItem(
      '💪',
      'You reached your protein goal today.',
      '1h ago',
      _NotificationFilter.goals,
    ),
    _NotificationItem(
      '🤖',
      'NutriAI created a new meal plan for you.',
      '3h ago',
      _NotificationFilter.nutriAi,
    ),
    _NotificationItem(
      '💧',
      'Don’t forget to drink water.',
      '5h ago',
      _NotificationFilter.goals,
    ),
    _NotificationItem(
      '🎯',
      "You're close to reaching today’s calorie goal.",
      'Yesterday',
      _NotificationFilter.goals,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filter == _NotificationFilter.all
        ? _items
        : _items.where((item) => item.category == _filter).toList();

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
          children: [
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Notifications',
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
            const SizedBox(height: 20),
            Wrap(
              spacing: 7,
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _filter == _NotificationFilter.all,
                  onTap: () =>
                      setState(() => _filter = _NotificationFilter.all),
                ),
                _FilterChip(
                  label: 'Goals',
                  selected: _filter == _NotificationFilter.goals,
                  onTap: () =>
                      setState(() => _filter = _NotificationFilter.goals),
                ),
                _FilterChip(
                  label: '✦ NutriAI',
                  selected: _filter == _NotificationFilter.nutriAi,
                  onTap: () =>
                      setState(() => _filter = _NotificationFilter.nutriAi),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in visibleItems) ...[
              _NotificationCard(item: item),
              const SizedBox(height: 10),
            ],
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

  const _NotificationItem(this.emoji, this.message, this.time, this.category);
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
    return Material(
      color: selected ? AppColors.primary : context.nutriSurface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            border: selected ? null : Border.all(color: context.nutriBorder),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : context.nutriTextPrimary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final _NotificationItem item;

  const _NotificationCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.category == _NotificationFilter.nutriAi
                  ? AppColors.aiPurple.withValues(alpha: 0.12)
                  : context.nutriIconTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(item.emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.message,
                  style: TextStyle(
                    color: context.nutriTextPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.time,
                  style: TextStyle(
                    color: context.nutriTextSecondary,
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
