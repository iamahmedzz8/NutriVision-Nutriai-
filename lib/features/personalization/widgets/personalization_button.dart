import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class PersonalizationButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool loading;

  const PersonalizationButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.nutriPrimary,
          foregroundColor: context.nutriOnPrimary,
          disabledBackgroundColor: context.nutriPrimary.withAlpha(150),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: loading
            ? SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.nutriOnPrimary,
          ),
        )
            : Text(
          label,
          style:
          const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}