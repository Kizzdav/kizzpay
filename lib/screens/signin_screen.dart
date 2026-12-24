import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/home_screen.dart';
import 'package:sign_in/screens/signup_screen.dart';
import 'package:sign_in/screens/forgot_password_screen.dart';
import 'package:sign_in/screens/verify_email_screen.dart';
import 'package:sign_in/screens/biometric_setup_screen.dart';
import 'package:sign_in/services/pin_service.dart';
import 'package:sign_in/services/user_service.dart';
import 'package:sign_in/utils/auth_errors.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AnimationController _rotationController;

  bool _passwordVisible = false;
  bool _submitting = false;

  static const _background = Color(0xFF080D20);
  static const _field = Color(0xFF151D3A);
  static const _blue = Color(0xFF3168F5);
  static const _muted = Color(0xFFA8B2D0);

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_submitting || !_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    _rotationController.repeat();

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      final user = credential.user;
      if (user == null) throw StateError('Firebase did not return a user.');

      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      if (refreshedUser == null) {
        throw StateError('Your sign-in session could not be refreshed.');
      }

      await UserService.ensureProfile(refreshedUser);
      if (!mounted) return;

      _rotationController.stop();
      setState(() => _submitting = false);

      if (!refreshedUser.emailVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VerifyEmailScreen()),
        );
        return;
      }

      await _continueAfterPasswordLogin();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _showMessage(authErrorMessage(error.code));
    } catch (error) {
      debugPrint('KizzPay sign-in failed: $error');
      if (!mounted) return;
      _showMessage('Unable to sign in right now. Please try again.');
    } finally {
      _rotationController.stop();
      if (mounted && _submitting) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _continueAfterPasswordLogin() async {
    final available = await PinService.biometricAvailable();
    final enabled = await PinService.biometricEnabled();
    if (!mounted) return;

    if (available && !enabled) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const BiometricSetupScreen(
            destination: HomeScreen(),
          ),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Future<void> _useFingerprint() async {
    if (_submitting) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Sign in with your password first to set up fingerprint login.');
      return;
    }

    final available = await PinService.biometricAvailable();
    final enabled = await PinService.biometricEnabled();
    if (!mounted) return;

    if (!available) {
      _showMessage('Fingerprint authentication is not available on this device.');
      return;
    }

    if (!enabled) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const BiometricSetupScreen(
            destination: HomeScreen(),
          ),
        ),
      );
      return;
    }

    final authenticated = await PinService.authenticateBiometric(
      'Authenticate to open your KizzPay account',
    );
    if (!mounted) return;

    if (authenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      _showMessage('Fingerprint authentication was not completed.');
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Enter your email address first.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) _showMessage('Password reset link sent to $email.');
    } on FirebaseAuthException catch (error) {
      if (mounted) _showMessage(authErrorMessage(error.code));
    } catch (_) {
      if (mounted) _showMessage('Could not send the reset link. Try again.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF202A49),
        ),
      );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF697493)),
      prefixIcon: Icon(icon, color: _muted, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: _field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFF344268)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _blue, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE45B68)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE45B68), width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight - 54),
                  child: IntrinsicHeight(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 82,
                            height: 82,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _blue,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: const Color(0xFF8EAEFF), width: 1),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x553166F5),
                                  blurRadius: 22,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Text(
                              'K',
                              style: TextStyle(
                                color: Color(0xFFFFE38B),
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 42),
                          const Text(
                            'Welcome back',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Log in to your KizzPay account',
                            style: TextStyle(color: _muted, fontSize: 16),
                          ),
                          const SizedBox(height: 26),
                          const Text('Email', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              hint: 'you@example.com',
                              icon: Icons.mail_outline_rounded,
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty || !email.contains('@')) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          const Text('Password', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_passwordVisible,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _signIn(),
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              hint: 'Enter your password',
                              icon: Icons.lock_outline_rounded,
                              suffix: IconButton(
                                tooltip: _passwordVisible ? 'Hide password' : 'Show password',
                                onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                                icon: Icon(
                                  _passwordVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                  color: _muted,
                                ),
                              ),
                            ),
                            validator: (value) =>
                                (value == null || value.isEmpty) ? 'Enter your password' : null,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _submitting ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                              child: const Text(
                                'Forgot password?',
                                style: TextStyle(color: Color(0xFF8AB3FF), fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _signIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _blue,
                                disabledBackgroundColor: _blue.withValues(alpha: 0.75),
                                foregroundColor: Colors.white,
                                elevation: 8,
                                shadowColor: const Color(0x883166F5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_submitting) ...[
                                    AnimatedBuilder(
                                      animation: _rotationController,
                                      builder: (_, child) => Transform.rotate(
                                        angle: _rotationController.value * 2 * math.pi,
                                        child: child,
                                      ),
                                      child: const Icon(Icons.autorenew_rounded, size: 22),
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                  Text(
                                    _submitting ? 'Signing in...' : 'Log in',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Row(
                            children: [
                              Expanded(child: Divider(color: Color(0xFF34405F))),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 14),
                                child: Text('or', style: TextStyle(color: _muted)),
                              ),
                              Expanded(child: Divider(color: Color(0xFF34405F))),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Center(
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: _useFingerprint,
                                  borderRadius: BorderRadius.circular(22),
                                  child: Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      color: _field,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(color: const Color(0xFF8AB3FF)),
                                      boxShadow: const [
                                        BoxShadow(color: Color(0x443166F5), blurRadius: 20),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.fingerprint_rounded,
                                      color: Color(0xFFFFD166),
                                      size: 48,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Use fingerprint',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 28),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                const Text("New to KizzPay? ", style: TextStyle(color: _muted)),
                                GestureDetector(
                                  onTap: _submitting
                                      ? null
                                      : () => Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => const SignupScreen()),
                                          ),
                                  child: const Text(
                                    'Create account',
                                    style: TextStyle(
                                      color: Color(0xFF8AB3FF),
                                      fontWeight: FontWeight.w800,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
