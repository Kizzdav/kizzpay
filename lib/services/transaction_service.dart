import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class TxnItem {
  final String id;
  final String title;
  final String subtitle;
  final int amountKobo;
  final bool isCredit;
  final String category;
  final String status;
  final DateTime? createdAt;
  final String reference;

  const TxnItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountKobo,
    required this.isCredit,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.reference,
  });

  factory TxnItem.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final ts = d['createdAt'];
    return TxnItem(
      id: doc.id,
      title: (d['title'] as String?) ?? 'Transaction',
      subtitle: (d['subtitle'] as String?) ?? '',
      amountKobo: (d['amountKobo'] as num?)?.toInt() ?? 0,
      isCredit: d['type'] == 'credit',
      category: (d['category'] as String?) ?? 'other',
      status: (d['status'] as String?) ?? 'success',
      createdAt: ts is Timestamp ? ts.toDate() : null,
      reference: (d['reference'] as String?) ?? doc.id,
    );
  }
}

class TransactionService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _col(String uid) {
    return _db.collection('users').doc(uid).collection('transactions');
  }

  // A live feed, newest first.
  static Stream<List<TxnItem>> watch(String uid, {int limit = 50}) {
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(TxnItem.fromDoc).toList());
  }

  // TEMPORARY. Saves a row marked "demo" so you can test History.
  // It does not change the balance. Remove it when the backend exists,
  // because real transactions will be written only by the server.
  static Future<void> recordDemo({
    required String category,
    required String title,
    required String subtitle,
    required int amountNaira,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await _col(user.uid).add({
        'title': title,
        'subtitle': subtitle,
        'amountKobo': amountNaira * 100,
        'type': 'debit',
        'category': category,
        'status': 'demo',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('recordDemo failed: $e');
    }
  }
}