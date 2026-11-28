import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class PinService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final LocalAuthentication _auth = LocalAuthentication();

  static const int maxAttempts = 5;
  static const Duration lockDuration = Duration(minutes: 5);

  // Keys are per user, so two accounts on one phone never share a PIN.
  static String _key(String name) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'none';
    return '${name}_$uid';
  }

  static String _hash(String salt, String pin) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }

  static Future<bool> hasPin() async {
    final saved = await _storage.read(key: _key('pin_hash'));
    return saved != null;
  }

  static Future<void> setPin(String pin) async {
    final random = Random.secure();
    final salt = base64UrlEncode(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    await _storage.write(key: _key('pin_salt'), value: salt);
    await _storage.write(key: _key('pin_hash'), value: _hash(salt, pin));
    await _storage.write(key: _key('pin_fails'), value: '0');
    await _storage.delete(key: _key('pin_lock'));
  }

  static Future<int> _fails() async {
    final raw = await _storage.read(key: _key('pin_fails'));
    return int.tryParse(raw ?? '0') ?? 0;
  }

  static Future<int> attemptsLeft() async {
    return max(0, maxAttempts - await _fails());
  }

  // How long the user must wait, or null when not locked.
  static Future<Duration?> lockRemaining() async {
    final raw = await _storage.read(key: _key('pin_lock'));
    if (raw == null) return null;
    final until = DateTime.fromMillisecondsSinceEpoch(int.tryParse(raw) ?? 0);
    final left = until.difference(DateTime.now());
    if (left <= Duration.zero) {
      await _storage.delete(key: _key('pin_lock'));
      await _storage.write(key: _key('pin_fails'), value: '0');
      return null;
    }
    return left;
  }

  // True when the PIN is right. Counts wrong tries and locks after too many.
  static Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _key('pin_salt'));
    final saved = await _storage.read(key: _key('pin_hash'));
    if (salt == null || saved == null) return false;

    if (_hash(salt, pin) == saved) {
      await _storage.write(key: _key('pin_fails'), value: '0');
      return true;
    }

    final fails = await _fails() + 1;
    await _storage.write(key: _key('pin_fails'), value: '$fails');
    if (fails >= maxAttempts) {
      final until = DateTime.now().add(lockDuration).millisecondsSinceEpoch;
      await _storage.write(key: _key('pin_lock'), value: '$until');
    }
    return false;
  }

  // ---------- Fingerprint ----------

  static Future<bool> biometricAvailable() async {
    if (kIsWeb) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return supported && canCheck;
    } catch (e) {
      debugPrint('biometric check failed: $e');
      return false;
    }
  }

  static Future<bool> biometricEnabled() async {
    final value = await _storage.read(key: _key('bio_on'));
    return value == '1';
  }

  static Future<void> setBiometricEnabled(bool on) async {
    await _storage.write(key: _key('bio_on'), value: on ? '1' : '0');
  }

  static Future<bool> authenticateBiometric(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (e) {
      debugPrint('biometric error: $e');
      return false;
    }
  }
}