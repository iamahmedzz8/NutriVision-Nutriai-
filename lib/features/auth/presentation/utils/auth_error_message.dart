import 'package:nutrivision/l10n/app_localizations.dart';

import '../../domain/failures/auth_failure.dart';


String authErrorMessage(AppLocalizations l10n, AuthFailureType type) {
  switch (type) {
    case AuthFailureType.invalidCredentials:
      return 'Incorrect email or password';
    case AuthFailureType.invalidEmail:
      return 'Please enter a valid email address';
    case AuthFailureType.userDisabled:
      return 'This account has been disabled';
    case AuthFailureType.emailAlreadyInUse:
      return 'An account already exists with this email';
    case AuthFailureType.weakPassword:
      return 'The password is too weak';
    case AuthFailureType.tooManyRequests:
      return 'Too many attempts. Please try again later';
    case AuthFailureType.network:
      return 'No internet connection. Please check your network';
    case AuthFailureType.operationNotAllowed:
      return 'Email sign-in is not enabled';
    case AuthFailureType.unknown:
      return 'Something went wrong. Please try again';
  }
}