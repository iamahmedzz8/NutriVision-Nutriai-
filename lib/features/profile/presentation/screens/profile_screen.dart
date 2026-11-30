import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/services/prefs_service.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/nutri_reveal.dart';
import 'package:nutrivision/features/goals/view/goals_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/notifications_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/settings_screen.dart';
import 'package:nutrivision/features/profile/presentation/widgets/profile_menu_tile.dart';

/// The sample profile shown in the design. Replace these values when profile
/// and progress data become available from the app's data layer.
class ProfileScreen extends StatefulWidget {
  final bool isActive;

  const ProfileScreen({super.key, this.isActive = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String get _language => PrefsService.language == 'ar' ? 'العربية' : 'English';

  void _showUnavailable(String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$title is coming soon.')));
  }

  void _showPersonalInformation() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Name'),
                trailing: Text('Ahmed'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Age'),
                trailing: Text('23 years'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Goal'),
                trailing: Text('Lose fat, keep muscle'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Weight goal'),
                trailing: Text('78kg → 74kg'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker() {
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Language',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              for (final option in const [('en', 'English'), ('ar', 'العربية')])
                ListTile(
                  title: Text(option.$2),
                  trailing: PrefsService.language == option.$1
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () async {
                    await PrefsService.setLanguage(option.$1);
                    if (!mounted) return;
                    setState(() {});
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryText = context.nutriTextPrimary;
    final secondaryText = context.nutriTextSecondary;

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 35, 18, 24),
          children: [
            NutriReveal(
              play: widget.isActive,
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ahmed',
                          style: TextStyle(
                            color: primaryText,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '23 yrs · Lose fat, keep muscle',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '78kg → 74kg',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            NutriReveal(
              play: widget.isActive,
              start: 0.15,
              child: Row(
                children: const [
                  _ProfileStat(
                    value: '1,980',
                    label: 'Calories',
                    color: AppColors.accentOrange,
                  ),
                  _ProfileStat(
                    value: '132g',
                    label: 'Protein',
                    color: AppColors.primary,
                  ),
                  _ProfileStat(value: '86', label: 'Meals'),
                  _ProfileStat(value: '7🔥', label: 'Streak'),
                ],
              ),
            ),
            const SizedBox(height: 22),
            NutriReveal(
              play: widget.isActive,
              start: 0.3,
              child: Container(
                decoration: BoxDecoration(
                  color: context.nutriSurface,
                  borderRadius: BorderRadius.circular(21),
                  boxShadow: context.nutriCardShadow,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    ProfileMenuTile(
                      icon: '👤',
                      label: 'Personal Information',
                      onTap: _showPersonalInformation,
                    ),
                    ProfileMenuTile(
                      icon: '🎯',
                      label: 'Nutrition Goals',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const GoalsScreen(),
                        ),
                      ),
                    ),
                    ProfileMenuTile(
                      icon: '🥗',
                      label: 'Preferences',
                      onTap: () => _showUnavailable('Preferences'),
                    ),
                    ProfileMenuTile(
                      iconData: Icons.favorite_border_rounded,
                      label: 'Favorites',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.favorites),
                    ),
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
                      icon: '🌐',
                      label: 'Language',
                      value: _language,
                      onTap: _showLanguagePicker,
                    ),
                    ProfileMenuTile(
                      icon: '⚙️',
                      label: 'Settings',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                    ),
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

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final Color? color;

  const _ProfileStat({required this.value, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color ?? context.nutriTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(color: context.nutriTextSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
