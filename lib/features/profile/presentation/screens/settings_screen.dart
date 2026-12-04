
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/localization/locale_cubit.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/theme/theme_cubit.dart';
import 'package:nutrivision/core/widgets/app_back_button.dart';
import 'package:nutrivision/core/widgets/nutri_reveal.dart';
import 'package:nutrivision/features/profile/presentation/screens/notifications_screen.dart';
import 'package:nutrivision/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isChoosing = false;

  void _unavailable(String feature) {
    final l10n = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.comingSoon(feature)),
        ),
      );
  }

  Future<String?> _choose(
      String title,
      List<(String, String)> options,
      String selected,
      ) async {
    if (_isChoosing || !mounted) return null;

    _isChoosing = true;

    try {
      return await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        sheetAnimationStyle: AnimationStyle.noAnimation,
        builder: (sheetContext) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              16, 8, 16, 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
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
                      Navigator.of(sheetContext).pop(option.$1);
                    },
                  ),
              ],
            ),
          ),
        ),
      );
    } finally {
      _isChoosing = false;
    }
  }

  Future<void> _selectLanguage() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LocaleCubit>();

    final selectedLanguage = await _choose(
      l10n.language,
      const [
        ('en', 'English'),
        ('ar', 'العربية'),
      ],
      cubit.state.languageCode,
    );

    if (!mounted || selectedLanguage == null) return;

    await cubit.changeLanguage(selectedLanguage);
  }

  Future<void> _selectUnits() async {
    final l10n = AppLocalizations.of(context);

    final selectedUnits = await _choose(
      l10n.units,
      const [
        ('metric', 'kg · cm'),
        ('imperial', 'lb · in'),
      ],
      PrefsService.units,
    );

    if (!mounted || selectedUnits == null) return;

    await PrefsService.setUnits(selectedUnits);

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _selectTheme() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ThemeCubit>();

    final selectedTheme = await _choose(
      l10n.darkMode,
      [
        ('system', l10n.useDeviceSetting),
        ('light', l10n.off),
        ('dark', l10n.on),
      ],
      cubit.state.name,
    );

    if (!mounted || selectedTheme == null) return;

    switch (selectedTheme) {
      case 'dark':
        cubit.setDarkMode();
      case 'light':
        cubit.setLightMode();
      default:
        cubit.setSystemMode();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mode = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            18, 30, 18, 24,
          ),
          children: [
            NutriReveal(
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.settings,
                      style: TextStyle(
                        color: context.nutriTextPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Account
            NutriReveal(
              start: 0.1,
              child: _SettingsSection(
                title: l10n.account,
                children: [
                  ProfileMenuTile(
                    icon: '✎',
                    label: l10n.editProfile,
                    onTap: () =>
                        _unavailable(l10n.editProfile),
                  ),
                  ProfileMenuTile(
                    icon: '🔑',
                    label: l10n.changePassword,
                    onTap: () =>
                        _unavailable(l10n.changePassword),
                  ),
                ],
              ),
            ),

            // Preferences
            NutriReveal(
              start: 0.2,
              child: _SettingsSection(
                title: l10n.preferences,
                children: [
                  ProfileMenuTile(
                    icon: '🔔',
                    label: l10n.notifications,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                        const NotificationsScreen(),
                      ),
                    ),
                  ),
                  ProfileMenuTile(
                    icon: '📏',
                    label: l10n.units,
                    value: PrefsService.units == 'imperial'
                        ? 'lb · in'
                        : 'kg · cm',
                    onTap: _selectUnits,
                  ),
                  ProfileMenuTile(
                    icon: '🌐',
                    label: l10n.language,
                    value: locale.languageCode == 'ar'
                        ? 'العربية'
                        : 'English',
                    onTap: _selectLanguage,
                  ),
                  ProfileMenuTile(
                    icon: '🌙',
                    label: l10n.darkMode,
                    value: switch (mode) {
                      ThemeMode.dark => l10n.on,
                      ThemeMode.light => l10n.off,
                      ThemeMode.system => l10n.system,
                    },
                    onTap: _selectTheme,
                  ),
                ],
              ),
            ),

            // Privacy and Security
            NutriReveal(
              start: 0.3,
              child: _SettingsSection(
                title: l10n.privacyAndSecurity,
                children: [
                  ProfileMenuTile(
                    icon: '🛡️',
                    label: l10n.privacyPolicy,
                    onTap: () =>
                        _unavailable(l10n.privacyPolicy),
                  ),
                  ProfileMenuTile(
                    icon: '🔒',
                    label: l10n.security,
                    onTap: () =>
                        _unavailable(l10n.security),
                  ),
                ],
              ),
            ),

            // Support
            NutriReveal(
              start: 0.4,
              child: _SettingsSection(
                title: l10n.support,
                children: [
                  ProfileMenuTile(
                    icon: '❔',
                    label: l10n.helpCenter,
                    onTap: () =>
                        _unavailable(l10n.helpCenter),
                  ),
                  ProfileMenuTile(
                    icon: 'ℹ️',
                    label: l10n.aboutNutriVision,
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: l10n.appName,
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

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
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
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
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
