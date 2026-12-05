import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  PrefsService._();

  static const String _kOnboardingCompleted =
      'nutrivision_onboarding_completed';
  static const String _kLanguageSelected = 'nutrivision_language_selected';
  static const String _kPersonalizationCompleted =
      'nutrivision_personalization_completed';
  static const String _kRememberMe = 'nutrivision_remember_me';
  static const String _kSavedEmail = 'nutrivision_saved_email';
  static const String _kThemeMode = 'nutrivision_theme_mode';
  static const String _kLanguage = 'nutrivision_language';
  static const String _kUnits = 'nutrivision_units';
  static const String _kLastPreferenceUserId =
      'nutrivision_last_preference_user_id';
  static const String _kFcmTokenOwner = 'nutrivision_fcm_token_owner';
  static const String _kRequestedPushPermission =
      'nutrivision_requested_push_permission';

  static SharedPreferences? _prefs;

  static Future<void> init({SharedPreferences? preferences}) async {
    _prefs ??= preferences ?? await SharedPreferences.getInstance();
  }

  static SharedPreferences get _instance {
    final prefs = _prefs;

    if (prefs == null) {
      throw StateError('PrefsService.init() must be called before use.');
    }

    return prefs;
  }

  // Language
  static String get language => _instance.getString(_kLanguage) ?? 'en';

  static Future<void> setLanguage(String value) async {
    await _instance.setString(_kLanguage, value);
    await _instance.setBool(_kLanguageSelected, true);
  }

  static String get units => _instance.getString(_kUnits) ?? 'metric';

  static Future<void> setUnits(String value) =>
      _instance.setString(_kUnits, value);

  // Used only to prevent a previous account's device theme from appearing for
  // a different account before its Firestore preferences load.
  static String? get lastPreferenceUserId =>
      _instance.getString(_kLastPreferenceUserId);

  static Future<void> setLastPreferenceUserId(String uid) =>
      _instance.setString(_kLastPreferenceUserId, uid);

  static String? get fcmTokenOwner => _instance.getString(_kFcmTokenOwner);

  static Future<void> setFcmTokenOwner(String? uid) async {
    if (uid == null) {
      await _instance.remove(_kFcmTokenOwner);
    } else {
      await _instance.setString(_kFcmTokenOwner, uid);
    }
  }

  static bool get requestedPushPermission =>
      _instance.getBool(_kRequestedPushPermission) ?? false;

  static Future<void> markPushPermissionRequested() =>
      _instance.setBool(_kRequestedPushPermission, true);

  static bool get isLanguageSelected =>
      _instance.getBool(_kLanguageSelected) ?? false;

  // Onboarding
  static bool get isOnboardingCompleted =>
      _instance.getBool(_kOnboardingCompleted) ?? false;

  static Future<void> setOnboardingCompleted(bool value) {
    return _instance.setBool(_kOnboardingCompleted, value);
  }

  // Personalization
  static bool get isPersonalizationCompleted =>
      _instance.getBool(_kPersonalizationCompleted) ?? false;

  static Future<void> setPersonalizationCompleted(bool value) {
    return _instance.setBool(_kPersonalizationCompleted, value);
  }

  // Login preferences
  static bool get rememberMe => _instance.getBool(_kRememberMe) ?? false;

  static String get savedEmail => _instance.getString(_kSavedEmail) ?? '';

  static Future<void> saveLoginPreferences({
    required String email,
    required bool rememberMe,
  }) async {
    await _instance.setBool(_kRememberMe, rememberMe);

    if (rememberMe) {
      await _instance.setString(_kSavedEmail, email.trim());
    } else {
      await _instance.remove(_kSavedEmail);
    }
  }

  static Future<void> clearLoginPreferences({
    bool clearRememberedEmail = false,
  }) async {
    if (clearRememberedEmail) {
      await _instance.setBool(_kRememberMe, false);
      await _instance.remove(_kSavedEmail);
    }
  }

  // Theme
  static String get themeMode => _instance.getString(_kThemeMode) ?? 'system';

  static Future<void> setThemeMode(String value) {
    return _instance.setString(_kThemeMode, value);
  }
}
