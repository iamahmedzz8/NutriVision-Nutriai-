import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfile {
  final bool exists;
  final String uid;
  final String name;
  final String email;
  final int? age;
  final double? weightKg;
  final List<String> dietaryPreferences;

  const UserProfile({
    this.exists = true,
    required this.uid,
    required this.name,
    required this.email,
    this.age,
    this.weightKg,
    this.dietaryPreferences = const [],
  });

  factory UserProfile.fromDocument(
    String uid,
    Map<String, dynamic>? data,
    User user,
  ) {
    final rawPreferences = data?['dietaryPreferences'];
    return UserProfile(
      exists: data != null,
      uid: uid,
      name:
          (data?['name'] as String?)?.trim() ?? user.displayName?.trim() ?? '',
      email: user.email ?? (data?['email'] as String? ?? ''),
      age: data?['age'] is int ? data!['age'] as int : null,
      weightKg: (data?['weightKg'] as num?)?.toDouble(),
      dietaryPreferences: rawPreferences is List
          ? rawPreferences.whereType<String>().toList(growable: false)
          : const [],
    );
  }
}

class ProfilePreferences {
  final String? language;
  final String? themeMode;
  final bool notificationsEnabled;
  final bool mealRemindersEnabled;
  final bool hydrationRemindersEnabled;

  const ProfilePreferences({
    this.language,
    this.themeMode,
    this.notificationsEnabled = false,
    this.mealRemindersEnabled = false,
    this.hydrationRemindersEnabled = false,
  });

  factory ProfilePreferences.fromDocument(Map<String, dynamic>? data) =>
      ProfilePreferences(
        language: data?['language'] is String
            ? data!['language'] as String
            : null,
        themeMode: data?['themeMode'] is String
            ? data!['themeMode'] as String
            : null,
        notificationsEnabled: data?['notificationsEnabled'] == true,
        mealRemindersEnabled: data?['mealRemindersEnabled'] == true,
        hydrationRemindersEnabled: data?['hydrationRemindersEnabled'] == true,
      );
}

class ProfileRepository {
  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  ProfileRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : this._(auth, firestore);

  ProfileRepository._(
      this._auth,
      this._firestore,
      );

  /// A guest-only repository for previews and tests without Firebase startup.
  ProfileRepository.guest() : _auth = null, _firestore = null;

  FirebaseAuth get auth => _auth ?? (throw StateError('No account service'));
  FirebaseFirestore get firestore =>
      _firestore ?? (throw StateError('No database service'));

  User? get currentUser => _auth?.currentUser;
  Stream<User?> get users => _auth?.authStateChanges() ?? Stream.value(null);

  Stream<UserProfile> watchProfile(User user) => firestore
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map(
        (snapshot) => UserProfile.fromDocument(user.uid, snapshot.data(), user),
      );

  Future<void> updateProfile(
    User user, {
    required String name,
    required List<String> dietaryPreferences,
  }) async {
    if (auth.currentUser?.uid != user.uid) throw StateError('Session changed');
    final cleanedName = name.trim();
    final cleanedPreferences = dietaryPreferences
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (cleanedName.isEmpty ||
        cleanedName.length > 80 ||
        cleanedPreferences.length > 20 ||
        cleanedPreferences.any((value) => value.length > 60)) {
      throw ArgumentError('Invalid profile');
    }
    final reference = firestore.collection('users').doc(user.uid);
    // Update requires Nour's account document to exist and preserves uid/createdAt.
    await reference.update({
      'name': cleanedName,
      'dietaryPreferences': cleanedPreferences,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<ProfilePreferences> watchPreferences(User user) => firestore
      .collection('users')
      .doc(user.uid)
      .collection('settings')
      .doc('preferences')
      .snapshots()
      .map((snapshot) => ProfilePreferences.fromDocument(snapshot.data()));

  Future<void> updatePreference(User user, String field, bool value) async {
    if (auth.currentUser?.uid != user.uid) throw StateError('Session changed');
    if (!const {
      'notificationsEnabled',
      'mealRemindersEnabled',
      'hydrationRemindersEnabled',
    }.contains(field)) {
      throw ArgumentError.value(field, 'field');
    }
    await firestore
        .collection('users')
        .doc(user.uid)
        .collection('settings')
        .doc('preferences')
        .set({
          field: value,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<void> updateLanguage(User user, String language) async {
    if (language != 'en' && language != 'ar') {
      throw ArgumentError.value(language);
    }
    await _updateSetting(user, 'language', language);
  }

  Future<void> updateThemeMode(User user, String themeMode) async {
    if (!const {'system', 'light', 'dark'}.contains(themeMode)) {
      throw ArgumentError.value(themeMode);
    }
    await _updateSetting(user, 'themeMode', themeMode);
  }

  Future<void> _updateSetting(User user, String field, String value) async {
    if (auth.currentUser?.uid != user.uid) throw StateError('Session changed');
    await firestore
        .collection('users')
        .doc(user.uid)
        .collection('settings')
        .doc('preferences')
        .set({
          field: value,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }
}
