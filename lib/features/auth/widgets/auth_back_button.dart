import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.nutriSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.nutriBorder),
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: context.nutriTextPrimary,
        ),
      ),
    );
  }
}
