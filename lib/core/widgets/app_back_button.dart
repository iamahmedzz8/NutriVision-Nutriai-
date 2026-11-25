import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool showBorder;

  const AppBackButton({
    super.key,
    this.onTap,
    this.backgroundColor,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? context.nutriSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap ?? () => Navigator.maybePop(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 44,
          height: 43,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: showBorder ? Border.all(color: context.nutriBorder) : null,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.chevron_left_rounded,
            size: 26,
            color: context.nutriTextPrimary,
          ),
        ),
      ),
    );
  }
}
