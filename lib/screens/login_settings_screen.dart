import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/screens/kyc_screen.dart';
import 'package:sign_in/services/kyc_service.dart';
import 'package:sign_in/utils/app_colors.dart';

class LoginSettingsScreen extends StatelessWidget {
  const LoginSettingsScreen({super.key});

  Future<void> _resetPassword(BuildContext context) async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      messenger.showSnackBar(
        SnackBar(content: Text('Password reset link sent to $email')),
      );
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not send the link. Try again later.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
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
                      MaterialPageRoute(builder: (context) => const KycScreen()),
                    );
                  },
                );
              },
            ),
            _row(
              icon: Icons.password_rounded,
              title: 'Change Password',
              subtitle: 'We email you a reset link',
              onTap: () => _resetPassword(context),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: cardShadow(),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: kSoft,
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: kText,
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