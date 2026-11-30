import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';
import 'package:nutrivision/core/widgets/nutri_reveal.dart';
import 'package:nutrivision/features/profile/presentation/screens/notifications_screen.dart';
import 'package:nutrivision/features/profile/presentation/widgets/profile_menu_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _unavailable(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));
  }

  void _choose(
    String title,
    List<(String, String)> options,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final option in options)
                ListTile(
                  title: Text(option.$2),
                  trailing: selected == option.$1
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () {
                    onSelected(option.$1);
                    Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectLanguage() {
    _choose(
      'Language',
      const [('en', 'English'), ('ar', 'العربية')],
      PrefsService.language,
      (value) async {
        await PrefsService.setLanguage(value);
        if (mounted) setState(() {});
      },
    );
  }

  void _selectUnits() {
    _choose(
      'Units',
      const [('metric', 'kg · cm'), ('imperial', 'lb · in')],
      PrefsService.units,
      (value) async {
        await PrefsService.setUnits(value);
        if (mounted) setState(() {});
      },
    );
  }

  void _selectTheme() {
    final cubit = context.read<ThemeCubit>();
    _choose(
      'Dark Mode',
      const [
        ('system', 'Use device setting'),
        ('light', 'Off'),
        ('dark', 'On'),
      ],
      cubit.state.name,
      (value) {
        switch (value) {
          case 'dark':
            cubit.setDarkMode();
          case 'light':
            cubit.setLightMode();
          default:
            cubit.setSystemMode();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
          children: [
            NutriReveal(
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 12),
                  Text(
                    'Settings',
                    style: TextStyle(
                      color: context.nutriTextPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            NutriReveal(
              start: 0.1,
              child: _SettingsSection(
                title: 'Account',
                children: [
                  ProfileMenuTile(
                    icon: '✎',
                    label: 'Edit Profile',
                    onTap: () => _unavailable('Edit Profile'),
                  ),
                  ProfileMenuTile(
                    icon: '🔑',
                    label: 'Change Password',
                    onTap: () => _unavailable('Change Password'),
                  ),
                ],
              ),
            ),
            NutriReveal(
              start: 0.2,
              child: _SettingsSection(
                title: 'Preferences',
                children: [
                  ProfileMenuTile(
                    icon: '🔔',
                    label: 'Notifications',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    ),
                  ),
                  ProfileMenuTile(
                    icon: '📏',
                    label: 'Units',
                    value: PrefsService.units == 'imperial'
                        ? 'lb · in'
                        : 'kg · cm',
                    onTap: _selectUnits,
                  ),
                  ProfileMenuTile(
                    icon: '🌐',
                    label: 'Language',
                    value: PrefsService.language == 'ar'
                        ? 'العربية'
                        : 'English',
                    onTap: _selectLanguage,
                  ),
                  ProfileMenuTile(
                    icon: '🌙',
                    label: 'Dark Mode',
                    value: switch (mode) {
                      ThemeMode.dark => 'On',
                      ThemeMode.light => 'Off',
                      ThemeMode.system => 'System',
                    },
                    onTap: _selectTheme,
                  ),
                ],
              ),
            ),
            NutriReveal(
              start: 0.3,
              child: _SettingsSection(
                title: 'Privacy & Security',
                children: [
                  ProfileMenuTile(
                    icon: '🛡️',
                    label: 'Privacy Policy',
                    onTap: () => _unavailable('Privacy Policy'),
                  ),
                  ProfileMenuTile(
                    icon: '🔒',
                    label: 'Security',
                    onTap: () => _unavailable('Security'),
                  ),
                ],
              ),
            ),
            NutriReveal(
              start: 0.4,
              child: _SettingsSection(
                title: 'Support',
                children: [
                  ProfileMenuTile(
                    icon: '❔',
                    label: 'Help Center',
                    onTap: () => _unavailable('Help Center'),
                  ),
                  ProfileMenuTile(
                    icon: 'ℹ️',
                    label: 'About NutriVision',
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'NutriVision',
                      applicationVersion: '1.0.0',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 6),
            child: Text(
              title,
              style: TextStyle(
                color: context.nutriTextSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: context.nutriSurface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: context.nutriCardShadow,
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
