import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class MacroStatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const MacroStatTile({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor ?? context.nutriTextPrimary,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: context.nutriTextSecondary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
