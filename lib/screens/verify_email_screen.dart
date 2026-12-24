import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/account_welcome_screen.dart';
import 'package:sign_in/screens/signin_screen.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});
  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _sending = false;
  bool _checking = false;
  String? _message;
  User? get _user => FirebaseAuth.instance.currentUser;

  Future<void> _resendEmail() async {
    final user = _user;
    if (user == null || _sending || _checking) return;
    setState(() { _sending = true; _message = null; });
    try {
      await user.sendEmailVerification();
      if (mounted) setState(() => _message = 'A new verification email has been sent to ${user.email}.');
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _message = 'Could not send the email (${e.code}). Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _checkVerification() async {
    final user = _user;
    if (user == null || _checking || _sending) return;
    setState(() { _checking = true; _message = null; });
    try {
      await user.reload();
      final refreshed = FirebaseAuth.instance.currentUser;
      if (refreshed == null) throw StateError('Your session has expired. Sign in again.');
      if (!refreshed.emailVerified) {
        if (mounted) setState(() => _message = 'Your email is not verified yet. Open the link in your inbox, then check again.');
        return;
      }
      // Firebase Authentication is the source of truth for email verification.
      // Do not try to update the protected emailVerified Firestore field from the customer app.
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const AccountWelcomeScreen()), (_) => false);
    } catch (e) {
      debugPrint('KizzPay email verification check failed: $e');
      if (mounted) setState(() => _message = 'Unable to check verification right now. Please try again.');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SigninScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      backgroundColor: const Color(0xFF080D20),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
          child: Column(children: [
            Align(alignment: Alignment.centerRight, child: TextButton.icon(
              onPressed: _logout, icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Log out'), style: TextButton.styleFrom(foregroundColor: const Color(0xFF8AB3FF)))),
            const Spacer(),
            Container(width: 118, height: 118,
              decoration: BoxDecoration(color: const Color(0xFF172344), borderRadius: BorderRadius.circular(34),
                border: Border.all(color: const Color(0xFF456FCB))),
              child: const Icon(Icons.mark_email_read_rounded, color: Color(0xFFFFD166), size: 66)),
            const SizedBox(height: 32),
            const Text('Verify your email', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text('We sent a verification link to ${user?.email ?? 'your email address'}. Verify your email to finish creating your KizzPay account.',
              textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFA8B2D0), fontSize: 15, height: 1.5)),
            if (_message != null) ...[
              const SizedBox(height: 20),
              Text(_message!, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFFD166), height: 1.4)),
            ],
            const Spacer(),
            SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
              onPressed: (_sending || _checking) ? null : _checkVerification,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3168F5), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: _checking ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('I have verified my email', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)))),
            const SizedBox(height: 12),
            TextButton(onPressed: (_sending || _checking) ? null : _resendEmail,
              child: Text(_sending ? 'Sending verification email...' : 'Resend verification email',
                style: const TextStyle(color: Color(0xFF8AB3FF), fontWeight: FontWeight.w800))),
          ]),
        )),
      ),
    );
  }
}