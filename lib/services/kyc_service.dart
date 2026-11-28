import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class KycService {
  // The current level (0 to 3). Screens listen to it and update by themselves.
  static final ValueNotifier<int> tier = ValueNotifier<int>(0);

  static bool get emailVerified {
    return FirebaseAuth.instance.currentUser?.emailVerified ?? false;
  }

  static String get phoneNumber {
    return FirebaseAuth.instance.currentUser?.phoneNumber ?? '';
  }

  static bool get phoneVerified => phoneNumber.isNotEmpty;

  // Tier 1 comes from Firebase Auth (email and phone both verified).
  // Tiers 2 and 3 are written to the user document by the backend after a
  // real NIN or BVN check. The app can never write that field.
  static Future<void> refresh() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      tier.value = 0;
      return;
    }

    try {
      await user.reload();
    } catch (e) {
      debugPrint('kyc reload failed: $e');
    }

    final base = (emailVerified && phoneVerified) ? 1 : 0;

    var server = 0;
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      server = (snap.data()?['kycTier'] as num?)?.toInt() ?? 0;
    } catch (e) {
      debugPrint('kyc read failed: $e');
    }

    tier.value = max(base, min(3, max(0, server)));
  }
}