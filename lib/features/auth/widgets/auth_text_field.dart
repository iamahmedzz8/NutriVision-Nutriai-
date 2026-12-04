
import 'package:material_ui/material_ui.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textDirection,
  });

  final String label;
  final String hint;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final inputDirection =
        textDirection ??
            (obscureText ||
                keyboardType == TextInputType.emailAddress
                ? TextDirection.ltr
                : Directionality.of(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.start,
          style: textTheme.labelLarge,
        ),

        const SizedBox(height: 6),

        TextField(
          obscureText: obscureText,
          keyboardType: keyboardType,
          textDirection: inputDirection,
          textAlign: TextAlign.start,
          autocorrect: !obscureText &&
              keyboardType != TextInputType.emailAddress,
          enableSuggestions: !obscureText &&
              keyboardType != TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: hint,
            hintTextDirection: Directionality.of(context),
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}
