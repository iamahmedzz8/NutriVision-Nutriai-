import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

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
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(question, style: textTheme.bodyMedium),
        const SizedBox(width: 4),
        InkWell(
          onTap: onActionTap,
          child: Text(
            actionText,
            style: textTheme.labelLarge?.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}