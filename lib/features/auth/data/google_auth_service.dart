import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  GoogleAuthService._();

  static bool _initialized = false;

  // Firebase Console > Authentication > Sign-in method > Google
  // > Web SDK configuration > Web client ID
  static const String _webClientId = '913908955172-cp5i7b2r3rphea8m7m9ulov8hjvrbpp0.apps.googleusercontent.com';

  /// Returns true if signed in, false if the user cancelled.
  static Future<bool> signIn() async {
    if (!_initialized) {
      await GoogleSignIn.instance.initialize(serverClientId: _webClientId);
      _initialized = true;
    }

    try {
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;

      if (idToken == null) {
        throw Exception('Google did not return an ID token');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await FirebaseAuth.instance.signInWithCredential(credential);
      return true;
    } on GoogleSignInException catch (e) {
      debugPrint('GOOGLE SIGNIN EXCEPTION: code=${e.code} | ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
  }
}