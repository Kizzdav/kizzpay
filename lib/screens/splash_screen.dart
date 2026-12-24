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
  late final Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scale = Tween<double>(begin: .92, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _rotation = Tween<double>(begin: -.035, end: .035).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _continueAfterSplash();
  }

  Future<void> _continueAfterSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    Widget destination;
    if (user == null) {
      destination = const WelcomeScreen();
    } else {
      try {
        await user.reload();
      } catch (_) {
        // Keep the persisted Firebase session if refresh is temporarily unavailable.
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
          if (biometricEnabled && biometricAvailable) {
            var displayName = refreshed.displayName?.trim() ?? '';
            try {
              final profile = await UserService.fetch(refreshed.uid);
              if (profile != null && profile.name.trim().isNotEmpty) {
                displayName = profile.name.trim();
              }
            } catch (error) {
              debugPrint('Could not load saved display name: $error');
            }
            destination = BiometricUnlockScreen(userName: displayName);
          } else {
            destination = const HomeScreen();
          }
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
                child: AnimatedBuilder(
                  animation: _rotation,
                  builder: (context, child) => Transform.rotate(
                    angle: _rotation.value,
                    child: child,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5794FF), Color(0xFF2149D8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white30),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x663166F5),
                              blurRadius: 34,
                              offset: Offset(0, 14),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'K',
                          style: TextStyle(
                            color: Color(0xFFFFE38B),
                            fontSize: 66,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'KizzPay',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your money, one wallet',
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      const SizedBox(height: 46),
                      SizedBox(
                        width: 110,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: const LinearProgressIndicator(
                            minHeight: 5,
                            backgroundColor: Color(0x443A4B75),
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFD166)),
                          ),
                        ),
                      ),
                    ],
                  ),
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
