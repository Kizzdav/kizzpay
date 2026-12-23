import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/screens/kyc_screen.dart';
import 'package:sign_in/services/kyc_service.dart';
import 'package:sign_in/services/pin_service.dart';
import 'package:sign_in/utils/app_colors.dart';

class LoginSettingsScreen extends StatefulWidget {
  const LoginSettingsScreen({super.key});

  @override
  State<LoginSettingsScreen> createState() => _LoginSettingsScreenState();
}

class _LoginSettingsScreenState extends State<LoginSettingsScreen> {
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  bool _checkingBiometrics = true;
  bool _updatingBiometrics = false;

  @override
  void initState() {
    super.initState();
    _loadBiometrics();
  }

  Future<void> _loadBiometrics() async {
    final available = await PinService.biometricAvailable();
    final enabled = await PinService.biometricEnabled();
    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      _biometricEnabled = available && enabled;
      _checkingBiometrics = false;
    });
  }

  Future<void> _setBiometrics(bool enabled) async {
    if (_updatingBiometrics) return;

    if (enabled) {
      final verified = await PinService.authenticateBiometric(
        'Verify your fingerprint to enable KizzPay biometric login',
      );
      if (!mounted) return;
      if (!verified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fingerprint verification was not completed.')),
        );
        return;
      }
    }

    setState(() => _updatingBiometrics = true);
    try {
      await PinService.setBiometricEnabled(enabled);
      if (!mounted) return;
      setState(() => _biometricEnabled = enabled);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(enabled
              ? 'Fingerprint authentication enabled.'
              : 'Fingerprint authentication disabled.'),
        ),
      );
    } catch (error) {
      debugPrint('Could not update biometric preference: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update fingerprint settings.')),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingBiometrics = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return;

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset link sent to $email')),
      );
    } catch (error) {
      debugPrint('Password reset request failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send the link. Try again later.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const ServiceHeader(
              title: 'Login Settings',
              subtitle: 'Password, security and verification',
              icon: Icons.lock_rounded,
            ),
            const SizedBox(height: 18),
            ValueListenableBuilder<int>(
              valueListenable: KycService.tier,
              builder: (context, tier, _) {
                return _row(
                  icon: Icons.verified_user_rounded,
                  title: 'KYC Verification',
                  subtitle: tier == 0
                      ? 'Not verified yet'
                      : 'You are on Tier $tier of 3',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const KycScreen()),
                    );
                  },
                );
              },
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: cCard,
                borderRadius: BorderRadius.circular(22),
                boxShadow: cardShadow(),
              ),
              child: Row(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: cSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.fingerprint_rounded, color: kBlue),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fingerprint login',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: cText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _checkingBiometrics
                              ? 'Checking device support...'
                              : _biometricAvailable
                                  ? 'Use your fingerprint for quicker access'
                                  : 'Biometrics are not available on this device',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  if (_checkingBiometrics || _updatingBiometrics)
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Switch.adaptive(
                      value: _biometricEnabled,
                      onChanged: _biometricAvailable ? _setBiometrics : null,
                      activeTrackColor: kBlue,
                    ),
                ],
              ),
            ),
            _row(
              icon: Icons.password_rounded,
              title: 'Change Password',
              subtitle: 'We email you a reset link',
              onTap: _resetPassword,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cCard,
          borderRadius: BorderRadius.circular(22),
          boxShadow: cardShadow(),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: cSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: kBlue),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: cText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }
}
