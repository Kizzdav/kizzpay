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

  static UserProfile? _fromData(Map<String, dynamic>? data) {
    if (data == null) return null;
    final created = data['createdAt'];
    return UserProfile(
      name: (data['name'] as String?) ?? '',
      balanceKobo: (data['balanceKobo'] as num?)?.toInt() ?? 0,
      phone: (data['phone'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
      kycTier: (data['kycTier'] as num?)?.toInt() ?? 0,
      referralCount: (data['referralCount'] as num?)?.toInt() ?? 0,
      referralEarnedKobo: (data['referralEarnedKobo'] as num?)?.toInt() ?? 0,
      referredBy: (data['referredBy'] as String?) ?? '',
    );
  }

  static Future<void> createProfile(User user, String name) async {
  final userRef = _doc(user.uid);
  final batch = _db.batch();

  batch.set(userRef, {
    'name': name,
    'email': user.email,
    'balanceKobo': 0,
    'createdAt': FieldValue.serverTimestamp(),
  });

  batch.set(userRef.collection('wallets').doc('NGN'), {
    'currency': 'NGN',
    'balanceKobo': 0,
    'availableKobo': 0,
    'pendingKobo': 0,
    'status': 'active',
  });

  await batch.commit();
}

  static Future<void> ensureProfile(User user) async {
    final snap = await _doc(user.uid).get();
    if (snap.exists) return;
    final name = (user.displayName != null && user.displayName!.isNotEmpty)
        ? user.displayName!
        : (user.email?.split('@').first ?? 'User');
    await createProfile(user, name);
  }

  static Stream<UserProfile?> watch(String uid) {
    return _doc(uid).snapshots().map((snap) => _fromData(snap.data()));
  }

  static Future<UserProfile?> fetch(String uid) async {
    final snap = await _doc(uid).get();
    return _fromData(snap.data());
  }

  // The rules allow only these two fields to change.
  static Future<void> updateProfile(
    String uid, {
    required String name,
    required String phone,
  }) async {
    await _doc(uid).update({'name': name, 'phone': phone});
  }
}