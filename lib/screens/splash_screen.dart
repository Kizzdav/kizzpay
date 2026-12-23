import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/biometric_unlock_screen.dart';
import 'package:sign_in/screens/home_screen.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/screens/verify_email_screen.dart';
import 'package:sign_in/screens/welcome_screen.dart';
import 'package:sign_in/services/pin_service.dart';
import 'package:sign_in/services/user_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: .86, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _continueAfterSplash();
  }

  Future<void> _continueAfterSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    Widget destination;
    if (user == null) {
      destination = const WelcomeScreen();
    } else {
      try {
        await user.reload();
      } catch (_) {
        // If refresh is temporarily unavailable, keep the existing session.
      }
      final refreshed = FirebaseAuth.instance.currentUser;
      if (refreshed == null) {
        destination = const WelcomeScreen();
      } else {
        try {
          await UserService.ensureProfile(refreshed);
        } catch (error) {
          debugPrint('KizzPay startup profile check failed: $error');
          destination = const SigninScreen();
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => destination),
          );
          return;
        }

        if (!refreshed.emailVerified) {
          destination = const VerifyEmailScreen();
        } else {
          final biometricEnabled = await PinService.biometricEnabled();
          final biometricAvailable = await PinService.biometricAvailable();
          destination = biometricEnabled && biometricAvailable
              ? const BiometricUnlockScreen()
              : const HomeScreen();
        }
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => destination,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071A3B),
      body: Stack(
        children: [
          Positioned(top: -90, right: -65, child: _glow(240)),
          Positioned(bottom: -110, left: -70, child: _glow(260)),
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 94,
                      height: 94,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white24),
                      ),
                      padding: const EdgeInsets.all(15),
                      child: Image.asset(
                        'assets/images/kizzpay_logo_transparent.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.white,
                          size: 58,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'KizzPay',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pay Smart. Live Better.',
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 38),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _FeaturePill(icon: Icons.phone_android, label: 'Airtime'),
                        _FeaturePill(icon: Icons.wifi, label: 'Data'),
                        _FeaturePill(icon: Icons.card_giftcard, label: 'Gift cards'),
                        _FeaturePill(icon: Icons.sports_esports, label: 'Gaming'),
                      ],
                    ),
                    const SizedBox(height: 44),
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Your everyday payments, made simpler.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1565FF).withValues(alpha: .20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1565FF).withValues(alpha: .24),
              blurRadius: 90,
              spreadRadius: 25,
            ),
          ],
        ),
      );
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: const Color(0xFF82B1FF)),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      );
}
