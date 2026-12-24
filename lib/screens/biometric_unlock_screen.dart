import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/home_screen.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/services/pin_service.dart';

class BiometricUnlockScreen extends StatefulWidget {
  const BiometricUnlockScreen({super.key, this.userName = ''});

  final String userName;

  @override
  State<BiometricUnlockScreen> createState() => _BiometricUnlockScreenState();
}

class _BiometricUnlockScreenState extends State<BiometricUnlockScreen> {
  bool _working = false;
  bool _promptStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_promptStarted) {
        _promptStarted = true;
        _unlock();
      }
    });
  }

  Future<void> _unlock() async {
    if (_working) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Your saved session has expired. Please sign in with your password.');
      await _goToPasswordLogin();
      return;
    }

    setState(() => _working = true);
    final authenticated = await PinService.authenticateBiometric(
      'Unlock KizzPay for ${widget.userName.isEmpty ? 'your account' : widget.userName}',
    );

    if (!mounted) return;
    if (authenticated && FirebaseAuth.instance.currentUser != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
      return;
    }

    setState(() => _working = false);
    _showMessage('Fingerprint verification was not completed. Try again or use your password.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _goToPasswordLogin() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SigninScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.userName.trim().isEmpty
        ? 'Welcome back'
        : 'Welcome back, ${widget.userName.trim()}';

    return Scaffold(
      backgroundColor: const Color(0xFF080D20),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 34),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3168F5),
                    borderRadius: BorderRadius.circular(46),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x773166F5),
                        blurRadius: 38,
                        offset: Offset(0, 16),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fingerprint_rounded,
                    color: Color(0xFFFFD166),
                    size: 112,
                  ),
                ),
                const SizedBox(height: 44),
                Text(
                  displayName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Touch the fingerprint sensor to unlock your KizzPay account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFA8B2D0),
                    fontSize: 16,
                    height: 1.45,
                  ),
                ),
                const Spacer(flex: 3),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _working ? null : _unlock,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3168F5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _working
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Use fingerprint',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: _working ? null : _goToPasswordLogin,
                  child: const Text(
                    'Use password instead',
                    style: TextStyle(
                      color: Color(0xFF8AB3FF),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
