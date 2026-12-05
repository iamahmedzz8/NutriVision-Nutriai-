
import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.nutriPrimary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'N',
            style: textTheme.titleLarge?.copyWith(
              color: context.nutriOnPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        const SizedBox(height: 20),

        Text(
          title,
          style: textTheme.headlineMedium?.copyWith(
            color: context.nutriTextPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: context.nutriTextSecondary,
          ),
        ),
      ],
    );
  }
}
