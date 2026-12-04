
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/routes/app_routes.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/nutri_reveal.dart';
import 'package:nutrivision/features/goals/view/goals_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/notifications_screen.dart';
import 'package:nutrivision/features/profile/presentation/screens/settings_screen.dart';
import 'package:nutrivision/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  final bool isActive;

  const ProfileScreen({
    super.key,
    this.isActive = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _showUnavailable(String title) {
    final l10n = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.comingSoon(title)),
        ),
      );
  }

  void _showPersonalInformation() {
    final l10n = AppLocalizations.of(context);
    final arabic =
        Localizations.localeOf(context).languageCode == 'ar';

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            24, 8, 24, 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                arabic
                    ? 'المعلومات الشخصية'
                    : 'Personal Information',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(arabic ? 'الاسم' : 'Name'),
                trailing: Text(arabic ? 'أحمد' : 'Ahmed'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.age),
                trailing: Text(
                  arabic ? '23 سنة' : '23 years',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(arabic ? 'الهدف' : 'Goal'),
                trailing: Text(
                  arabic
                      ? 'خسارة الدهون والحفاظ على العضلات'
                      : 'Lose fat, keep muscle',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  arabic ? 'الوزن المستهدف' : 'Weight goal',
                ),
                trailing: const Text(
                  '78kg → 74kg',
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final primaryText = context.nutriTextPrimary;
    final secondaryText = context.nutriTextSecondary;

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            18, 35, 18, 24,
          ),
          children: [
            // Profile header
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
                    child: Text(
                      arabic ? 'أ' : 'A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          arabic ? 'أحمد' : 'Ahmed',
                          style: TextStyle(
                            color: primaryText,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          arabic
                              ? '23 سنة · خسارة الدهون والحفاظ على العضلات'
                              : '23 yrs · Lose fat, keep muscle',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          arabic
                              ? '78 كجم → 74 كجم'
                              : '78kg → 74kg',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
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

            // Profile statistics
            NutriReveal(
              play: widget.isActive,
              start: 0.15,
              child: Row(
                children: [
                  _ProfileStat(
                    value: '1,980',
                    label: l10n.calories,
                    color: AppColors.accentOrange,
                  ),
                  _ProfileStat(
                    value: arabic ? '132 جم' : '132g',
                    label: l10n.protein,
                    color: AppColors.primary,
                  ),
                  _ProfileStat(
                    value: '86',
                    label: arabic ? 'الوجبات' : 'Meals',
                  ),
                  _ProfileStat(
                    value: '7🔥',
                    label: arabic ? 'الاستمرارية' : 'Streak',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Profile menu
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
                      label: arabic
                          ? 'المعلومات الشخصية'
                          : 'Personal Information',
                      onTap: _showPersonalInformation,
                    ),
                    ProfileMenuTile(
                      icon: '🎯',
                      label: arabic
                          ? 'الأهداف الغذائية'
                          : 'Nutrition Goals',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const GoalsScreen(),
                        ),
                      ),
                    ),
                    ProfileMenuTile(
                      icon: '🥗',
                      label: l10n.preferences,
                      onTap: () =>
                          _showUnavailable(l10n.preferences),
                    ),
                    ProfileMenuTile(
                      iconData: Icons.favorite_border_rounded,
                      label: l10n.favorites,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.favorites,
                      ),
                    ),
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
                      icon: '⚙️',
                      label: l10n.settings,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                          const SettingsScreen(),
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

  const _ProfileStat({
    required this.value,
    required this.label,
    this.color,
  });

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
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.nutriTextSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
