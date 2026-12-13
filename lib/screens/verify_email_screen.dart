import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/home_screen.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/utils/color_utils.dart';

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

    setState(() {
      _sending = true;
      _message = null;
    });

    try {
      await user.sendEmailVerification();
      if (!mounted) return;
      setState(() {
        _message = 'A new verification email has been sent to ${user.email}.';
      });
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Could not send the email (${error.code}). Please try again.';
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _checkVerification() async {
    final user = _user;
    if (user == null || _checking || _sending) return;

    setState(() {
      _checking = true;
      _message = null;
    });

    try {
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;

      if (refreshedUser == null) {
        throw StateError('Your session has expired. Please sign in again.');
      }

      if (!refreshedUser.emailVerified) {
        if (!mounted) return;
        setState(() {
          _message = 'Your email is not verified yet. Open the link in your inbox, then check again.';
        });
        return;
      }

      // This field is a display/synchronization value only. Firebase Auth
      // remains the source of truth for whether the email is verified.
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(refreshedUser.uid)
            .update({'emailVerified': true});
      } catch (error) {
        debugPrint('Could not sync email verification field: $error');
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Unable to check verification right now. Please try again.';
      });
      debugPrint('KizzPay email verification check failed: $error');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SigninScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your email'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              hexStringToColor("030613"),
              hexStringToColor("050A1C"),
              hexStringToColor("020C26"),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.mark_email_read_outlined, size: 64, color: Colors.white),
                  const SizedBox(height: 20),
                  const Text(
                    'One last step',
                    style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We sent a verification link to ${user?.email ?? 'your email address'}. Verify your email to continue to KizzPay.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_sending || _checking) ? null : _checkVerification,
                      child: Text(_checking ? 'Checking...' : 'I have verified my email'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: (_sending || _checking) ? null : _resendEmail,
                      child: Text(_sending ? 'Sending...' : 'Resend verification email'),
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 18),
                    Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
