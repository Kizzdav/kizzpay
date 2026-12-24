import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/verify_email_screen.dart';
import 'package:sign_in/services/user_service.dart';
import 'package:sign_in/utils/auth_errors.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _showPassword = false;
  bool _showConfirm = false;

  static const _bg = Color(0xFF080D20);
  static const _field = Color(0xFF151D3A);
  static const _muted = Color(0xFFA8B2D0);
  static const _blue = Color(0xFF3168F5);

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _phone.dispose();
    _password.dispose(); _confirm.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF697493)),
    filled: true, fillColor: _field, suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF344268))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _blue, width: 1.4)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE45B68))),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE45B68))),
  );

  Widget _label(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
  );

  Future<void> _createAccount() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(), password: _password.text,
      );
      final user = credential.user;
      if (user == null) throw StateError('Firebase did not return the new account.');
      final name = _name.text.trim();
      await user.updateDisplayName(name);
      await UserService.createProfile(user, name, phone: _phone.text.trim());
      try {\n        await user.sendEmailVerification();\n      } on FirebaseAuthException catch (e) {\n        debugPrint('KizzPay verification email could not be sent: ${e.code}');\n      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VerifyEmailScreen()));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _message(authErrorMessage(e.code));
    } catch (e) {
      debugPrint('KizzPay signup failed: $e');
      if (!mounted) return;
      _message('We could not finish creating your account. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(value), behavior: SnackBarBehavior.floating, backgroundColor: const Color(0xFF202A49)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFF101936), _bg, Color(0xFF050916)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      )),
      child: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Form(key: _formKey, child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
          children: [
            const Text('Create account', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.6)),
            const SizedBox(height: 6),
            const Text('Join KizzPay in a minute.', style: TextStyle(color: _muted, fontSize: 16)),
            const SizedBox(height: 28),
            _label('Full name'),
            TextFormField(controller: _name, textCapitalization: TextCapitalization.words, style: const TextStyle(color: Colors.white), decoration: _decoration('Your full name'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name.' : null),
            const SizedBox(height: 17),
            _label('Email'),
            TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, autocorrect: false, style: const TextStyle(color: Colors.white), decoration: _decoration('you@example.com'),
              validator: (v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid email address.'),
            const SizedBox(height: 17),
            _label('Phone number'),
            TextFormField(controller: _phone, keyboardType: TextInputType.phone, style: const TextStyle(color: Colors.white), decoration: _decoration('080 0000 0000'),
              validator: (v) { final p = (v ?? '').replaceAll(' ', '').replaceAll('-', '').replaceAll('(', '').replaceAll(')', ''); return p.length == 11 && p.startsWith('0') && '789'.contains(p[1]) ? null : 'Enter a valid Nigerian mobile number (e.g. 08012345678).'; }),
            const SizedBox(height: 17),
            _label('Password'),
            TextFormField(controller: _password, obscureText: !_showPassword, style: const TextStyle(color: Colors.white), decoration: _decoration('At least 8 characters', suffix: IconButton(
              onPressed: () => setState(() => _showPassword = !_showPassword),
              icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: _muted))),
              validator: (v) => (v ?? '').length < 8 ? 'Use at least 8 characters.' : null),
            const SizedBox(height: 17),
            _label('Confirm password'),
            TextFormField(controller: _confirm, obscureText: !_showConfirm, style: const TextStyle(color: Colors.white), decoration: _decoration('At least 8 characters', suffix: IconButton(
              onPressed: () => setState(() => _showConfirm = !_showConfirm),
              icon: Icon(_showConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: _muted))),
              validator: (v) => v != _password.text ? 'Passwords do not match.' : null),
            const SizedBox(height: 26),
            SizedBox(height: 56, child: ElevatedButton(
              onPressed: _loading ? null : _createAccount,
              style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white, elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Sign up', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            )),
            const SizedBox(height: 28),
            Center(child: Wrap(alignment: WrapAlignment.center, children: [
              const Text('Already have an account? ', style: TextStyle(color: _muted)),
              GestureDetector(onTap: () => Navigator.pop(context), child: const Text('Log in',
                style: TextStyle(color: Color(0xFF8AB3FF), fontWeight: FontWeight.w800, decoration: TextDecoration.underline))),
            ])),
          ],
        )),
      ))),
    ),
  );
}