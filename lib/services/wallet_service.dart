
import 'package:cloud_firestore/cloud_firestore.dart';

class WalletAccount {
  final String currency;
  final int balanceKobo;
  final int availableKobo;
  final int pendingKobo;
  final String status;
  final DateTime? updatedAt;
  final bool exists;

  const WalletAccount({
    required this.currency,
    required this.balanceKobo,
    required this.availableKobo,
    required this.pendingKobo,
    required this.status,
    required this.updatedAt,
    required this.exists,
  });

  factory WalletAccount.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String currency,
  ) {
    if (!doc.exists) {
      return WalletAccount(
        currency: currency,
        balanceKobo: 0,
        availableKobo: 0,
        pendingKobo: 0,
        status: 'not_created',
        updatedAt: null,
        exists: false,
      );
    }

    final data = doc.data() ?? {};
    final timestamp = data['updatedAt'];

    return WalletAccount(
      currency: (data['currency'] as String?) ?? currency,
      balanceKobo: (data['balanceKobo'] as num?)?.toInt() ?? 0,
      availableKobo: (data['availableKobo'] as num?)?.toInt() ?? 0,
      pendingKobo: (data['pendingKobo'] as num?)?.toInt() ?? 0,
      status: (data['status'] as String?) ?? 'active',
      updatedAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,
      exists: true,
    );
  }
}

class WalletService {
  static final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  // Watch a user's wallet for a particular currency.
  // NGN is the first supported wallet.
  static Stream<WalletAccount> watchWallet({
    required String uid,
    String currency = 'NGN',
  }) {
    final currencyCode = currency.toUpperCase();

    return _db
        .collection('users')
        .doc(uid)
        .collection('wallets')
        .doc(currencyCode)
        .snapshots()
        .map(
          (doc) => WalletAccount.fromDoc(
            doc,
            currencyCode,
          ),
        );
  }
}
