import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

extension AppThemeColorsX on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get nutriBackground =>
      isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;

  Color get nutriSurface =>
      isDarkMode ? AppColors.darkSurface : AppColors.lightSurface;

  Color get nutriTextPrimary =>
      isDarkMode ? AppColors.darkText : AppColors.figmaTextPrimary;

  Color get nutriTextSecondary =>
      isDarkMode ? AppColors.darkSecondaryText : AppColors.figmaTextSecondary;

  Color get nutriBorder =>
      isDarkMode ? AppColors.darkBorder : AppColors.figmaBorder;

  Color get nutriIconTint =>
      isDarkMode ? AppColors.darkIconTint : AppColors.iconTint;

  List<BoxShadow> get nutriCardShadow => isDarkMode
      ? const []
      : const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ];
}
