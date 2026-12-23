import 'package:flutter/material.dart';
import 'package:sign_in/services/pin_service.dart';

class BiometricSetupScreen extends StatefulWidget {
  const BiometricSetupScreen({super.key, required this.destination});

  final Widget destination;

  @override
  State<BiometricSetupScreen> createState() => _BiometricSetupScreenState();
}

class _BiometricSetupScreenState extends State<BiometricSetupScreen> {
  bool _working = false;

  static const _blue = Color(0xFF3168F5);

  Future<void> _enableFingerprint() async {
    if (_working) return;
    setState(() => _working = true);

    final authenticated = await PinService.authenticateBiometric(
      'Verify your fingerprint to enable faster KizzPay sign-in',
    );

    if (!mounted) return;

    if (authenticated) {
      await PinService.setBiometricEnabled(true);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => widget.destination),
      );
    } else {
      setState(() => _working = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fingerprint verification was not completed. You can try again or continue without it.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _skip() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.destination),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    color: _blue,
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
                const SizedBox(height: 58),
                const Text(
                  'Use your fingerprint',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Log in and approve payments faster. You can turn this off in settings.',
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
                    onPressed: _working ? null : _enableFingerprint,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _blue.withValues(alpha: 0.7),
                      elevation: 8,
                      shadowColor: const Color(0x883166F5),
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
                            'Enable fingerprint',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: _working ? null : _skip,
                  child: const Text(
                    'Not now',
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
