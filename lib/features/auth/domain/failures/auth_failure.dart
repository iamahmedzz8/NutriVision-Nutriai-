enum AuthFailureType {
  invalidCredentials,
  invalidEmail,
  userDisabled,
  emailAlreadyInUse,
  weakPassword,
  tooManyRequests,
  network,
  operationNotAllowed,
  unknown,
}

class AuthFailure implements Exception {
  final AuthFailureType type;

  const AuthFailure(this.type);
}