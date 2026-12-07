
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.isPassword = false,
    this.enabled = true,
    this.suffixIcon,
    this.keyboardType,
    this.textDirection,
    this.controller,
    this.validator,
  });

  final String label;
  final String hint;
  final bool obscureText;
  final bool isPassword;
  final bool enabled;

  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  @override
  State<AuthTextField> createState() =>
      AuthTextFieldState();
}

class AuthTextFieldState extends State<AuthTextField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  String? _lastError;
  bool _shakeScheduled = false;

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
    if (!mounted ||
        !widget.enabled ||
        _shakeScheduled) {
      return;
    }

    _shakeScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _shakeScheduled = false;

      if (mounted && widget.enabled) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return;
        }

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

    final isPasswordField =
        widget.isPassword ||
            widget.obscureText ||
            widget.keyboardType ==
                TextInputType.visiblePassword;

    final isEmailField =
        widget.keyboardType ==
            TextInputType.emailAddress;

    final inputDirection =
        widget.textDirection ??
            (isPasswordField || isEmailField
                ? TextDirection.ltr
                : Directionality.of(context));

    final allowSuggestions =
        !isPasswordField && !isEmailField;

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
            final progress =
                _shakeController.value;

            final offset =
            progress == 0 || progress == 1
                ? 0.0
                : 8 *
                math.sin(
                  progress * math.pi * 4,
                ) *
                (1 - progress);

            return Transform.translate(
              offset: Offset(offset, 0),
              child: child,
            );
          },

          child: TextFormField(
            enabled: widget.enabled,
            controller: widget.controller,

            validator: widget.validator == null
                ? null
                : _validate,

            obscureText: widget.obscureText,

            keyboardType: isPasswordField
                ? TextInputType.visiblePassword
                : widget.keyboardType,

            textDirection: inputDirection,
            textAlign: TextAlign.start,

            style: textTheme.bodyLarge?.copyWith(
              color: context.nutriTextPrimary,
            ),

            cursorColor: theme.colorScheme.primary,

            autocorrect: allowSuggestions,
            enableSuggestions: allowSuggestions,

            decoration: InputDecoration(
              hintText: widget.hint,

              hintTextDirection:
              Directionality.of(context),

              filled: true,
              fillColor: context.nutriSurface,

              hintStyle:
              textTheme.bodyLarge?.copyWith(
                color: context.nutriTextSecondary,
              ),

              suffixIcon: widget.suffixIcon,

              suffixIconColor:
              context.nutriTextSecondary,

              contentPadding:
              const EdgeInsets.symmetric(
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
