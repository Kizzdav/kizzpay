import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfile {
  final String name;
  final int balanceKobo;
  final String phone;
  final String email;
  final DateTime? createdAt;
  final int kycTier;
  final int referralCount;
  final int referralEarnedKobo;
  final String referredBy;

  const UserProfile({
    required this.name,
    required this.balanceKobo,
    this.phone = '',
    this.email = '',
    this.createdAt,
    this.kycTier = 0,
    this.referralCount = 0,
    this.referralEarnedKobo = 0,
    this.referredBy = '',
  });
}

class UserService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> _doc(String uid) {
    return _db.collection('users').doc(uid);
  }

  static DateTime? _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static UserProfile? _fromData(Map<String, dynamic>? data) {
    if (data == null) return null;

    return UserProfile(
      name: (data['name'] as String?) ??
          (data['fullName'] as String?) ??
          '',
      balanceKobo: (data['balanceKobo'] as num?)?.toInt() ?? 0,
      phone: (data['phone'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      createdAt: _readDate(data['createdAt']),
      kycTier: (data['kycTier'] as num?)?.toInt() ?? 0,
      referralCount: (data['referralCount'] as num?)?.toInt() ?? 0,
      referralEarnedKobo: (data['referralEarnedKobo'] as num?)?.toInt() ?? 0,
      referredBy: (data['referredBy'] as String?) ?? '',
    );
  }

  /// Creates the customer profile expected by the shared KizzPay project.
  ///
  /// Wallet documents are intentionally not created here. The shared project
  /// does not yet expose a secure wallet-creation flow or wallet write rules.
  static Future<void> createProfile(User user, String name) async {
    final cleanName = name.trim();
    await _doc(user.uid).set({
      'uid': user.uid,
      'fullName': cleanName,
      // Keep the legacy mobile field so the existing Flutter UI still works.
      'name': cleanName,
      'email': (user.email ?? '').trim().toLowerCase(),
      'role': 'customer',
      'emailVerified': user.emailVerified,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> ensureProfile(User user) async {
    final snap = await _doc(user.uid).get();
    if (snap.exists) return;

    final name = (user.displayName != null && user.displayName!.trim().isNotEmpty)
        ? user.displayName!.trim()
        : (user.email?.split('@').first ?? 'User');

    await createProfile(user, name);
  }

  static Future<void> syncEmailVerification(User user) async {
    await _doc(user.uid).update({
      'emailVerified': user.emailVerified,
    });
  }

  static Stream<UserProfile?> watch(String uid) {
    return _doc(uid).snapshots().map((snap) => _fromData(snap.data()));
  }

  static Future<UserProfile?> fetch(String uid) async {
    final snap = await _doc(uid).get();
    return _fromData(snap.data());
  }

  // Keep both name fields synchronized for the web and mobile clients.
  static Future<void> updateProfile(
    String uid, {
    required String name,
    required String phone,
  }) async {
    final cleanName = name.trim();
    await _doc(uid).update({
      'name': cleanName,
      'fullName': cleanName,
      'phone': phone.trim(),
    });
  }
}
