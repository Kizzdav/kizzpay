import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/utils/auth_errors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  static const _blue = Color(0xFF3168F5);
  static const _muted = Color(0xFFA8B2D0);

  @override
  void dispose() { _email.dispose(); super.dispose(); }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _message('Enter the email address linked to your KizzPay account.');
      return;
    }
    if (_sending) return;
    setState(() => _sending = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) setState(() => _sent = true);
    } on FirebaseAuthException catch (e) {
      if (mounted) _message(authErrorMessage(e.code));
    } catch (_) {
      if (mounted) _message('We could not send the reset link. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(value), behavior: SnackBarBehavior.floating, backgroundColor: const Color(0xFF202A49)));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080D20),
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
          const Spacer(),
          Center(child: Container(width: 112, height: 112,
            decoration: BoxDecoration(color: const Color(0xFF172344), borderRadius: BorderRadius.circular(34), border: Border.all(color: const Color(0xFF456FCB))),
            child: Icon(_sent ? Icons.mark_email_read_rounded : Icons.lock_reset_rounded, color: const Color(0xFFFFD166), size: 62))),
          const SizedBox(height: 30),
          Center(child: Text(_sent ? 'Check your email' : 'Reset password',
            style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          Center(child: Text(_sent
            ? 'If an account exists for this email, a password reset link has been sent. Follow the instructions in your inbox.'
            : 'Enter the email address linked to your KizzPay account. We will send you a secure reset link.',
            textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 15, height: 1.5))),
          if (!_sent) ...[
            const SizedBox(height: 28),
            const Text('Email', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress, autocorrect: false,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(hintText: 'you@example.com', hintStyle: const TextStyle(color: Color(0xFF697493)),
                filled: true, fillColor: const Color(0xFF151D3A), prefixIcon: const Icon(Icons.mail_outline_rounded, color: _muted),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF344268))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF344268))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _blue)))),
          ],
          const Spacer(),
          if (!_sent) SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: _sending ? null : _send,
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: _sending ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Send reset link', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)))),
          if (_sent) SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: const Text('Back to login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)))),
        ]),
      )),
    ),
  );
}