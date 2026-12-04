
import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class AuthFooter extends StatelessWidget {
  const AuthFooter({
    super.key,
    required this.question,
    required this.actionText,
    required this.onActionTap,
  });

  final String question;
  final String actionText;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final actionColor = context.isDarkMode
        ? const Color(0xFF80CFAD)
        : theme.colorScheme.primary;

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 6,
        children: [
          Text(
            question,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: context.nutriTextSecondary,
            ),
          ),

          InkWell(
            onTap: onActionTap,
            child: Text(
              actionText,
              textAlign: TextAlign.center,
              style: textTheme.labelLarge?.copyWith(
                color: actionColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
