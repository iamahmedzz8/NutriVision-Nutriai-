import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class MetricFieldCard extends StatelessWidget {
  final String label;
  final String unit;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final bool decimal;

  const MetricFieldCard({
    super.key,
    required this.label,
    required this.unit,
    required this.initialValue,
    required this.onChanged,
    this.errorText,
    this.decimal = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 12),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: context.nutriCardShadow,
        border: errorText != null
            ? Border.all(color: AppColors.figmaError)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: context.nutriTextSecondary),
          ),
          TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            keyboardType: TextInputType.numberWithOptions(decimal: decimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
              ),
            ],
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: context.nutriTextPrimary,
            ),
            cursorColor: context.nutriPrimary,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: '0',
              hintStyle: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: context.nutriBorder,
              ),
              suffixText: unit,
              suffixStyle:
              TextStyle(fontSize: 14, color: context.nutriTextSecondary),
              isDense: true,
              contentPadding: const EdgeInsets.only(top: 6, bottom: 4),
            ),
          ),
          if (errorText != null)
            Text(
              errorText!,
              style: const TextStyle(fontSize: 12, color: AppColors.figmaError),
            ),
        ],
      ),
    );
  }
}