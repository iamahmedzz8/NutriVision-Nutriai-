import 'package:nutrivision/l10n/app_localizations.dart';

class AuthValidators {
  AuthValidators._();

  static final RegExp _emailRegex =
  RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');


  static String? fullName(String? value, AppLocalizations l10n) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your full name';
    if (v.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? email(String? value, AppLocalizations l10n) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email address';
    return null;
  }

  static String? password(String? value, AppLocalizations l10n) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter your password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(
      String? value,
      String original,
      AppLocalizations l10n,
      ) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please confirm your password';
    if (v != original) return 'Passwords do not match';
    return null;
  }
}