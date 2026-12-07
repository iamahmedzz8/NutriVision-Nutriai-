import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textDirection,
    this.controller,
    this.validator,
  });

  final String label;
  final String hint;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  @override
  State<AuthTextField> createState() => AuthTextFieldState();
}

class AuthTextFieldState extends State<AuthTextField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  String? _lastError;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void shake() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _shakeController.forward(from: 0);
      }
    });
  }

  String? _validate(String? value) {
    final error = widget.validator?.call(value);

    if (error != null && _lastError == null) {
      shake();
    }

    _lastError = error;

    return error;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final inputDirection = widget.textDirection ??
        (widget.obscureText ||
                widget.keyboardType == TextInputType.emailAddress
            ? TextDirection.ltr
            : Directionality.of(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          textAlign: TextAlign.start,
          style: textTheme.labelLarge?.copyWith(
            color: context.nutriTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            final progress = _shakeController.value;

            final offset = progress == 0 || progress == 1
                ? 0.0
                : 8 * math.sin(progress * math.pi * 4) * (1 - progress);

            return Transform.translate(
              offset: Offset(offset, 0),
              child: child,
            );
          },
          child: TextFormField(
            controller: widget.controller,
            validator: widget.validator == null ? null : _validate,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            textDirection: inputDirection,
            textAlign: TextAlign.start,
            style: textTheme.bodyLarge?.copyWith(
              color: context.nutriTextPrimary,
            ),
            cursorColor: theme.colorScheme.primary,
            autocorrect: !widget.obscureText &&
                widget.keyboardType != TextInputType.emailAddress,
            enableSuggestions: !widget.obscureText &&
                widget.keyboardType != TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintTextDirection: Directionality.of(context),
              filled: true,
              fillColor: context.nutriSurface,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: context.nutriTextSecondary,
              ),
              suffixIcon: widget.suffixIcon,
              suffixIconColor: context.nutriTextSecondary,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}