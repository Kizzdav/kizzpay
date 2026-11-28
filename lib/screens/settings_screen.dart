import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/screens/payment_security_screen.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/screens/profile_screen.dart';
import 'package:sign_in/screens/login_settings_screen.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  void _soon(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name is coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final shown = user?.displayName?.trim() ?? '';
    final name = shown.isNotEmpty ? shown : (user?.email?.split('@').first ?? 'User');
    final email = user?.email ?? '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: kText,
          ),
        ),
        const SizedBox(height: 18),
        _accountCard(name, email),
        const SizedBox(height: 14),
        _row(
          icon: Icons.person_rounded,
          title: 'My Profile',
          subtitle: 'View and update your account details',
                    onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          },
        ),

        _row(
          icon: Icons.lock_rounded,
          title: 'Login Settings',
          subtitle: 'Password, security and saved login',
                    onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LoginSettingsScreen(),
              ),
            );
          },
        ),
        _row(
          icon: Icons.payments_outlined,
          title: 'Bills / Payment Settings',
          subtitle: 'Manage transaction security PIN',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PaymentSecurityScreen(),
              ),
            );
          },
        ),
        _row(
          icon: Icons.dark_mode_rounded,
          title: 'Theme',
          subtitle: 'Change app appearance',
          onTap: () => _soon(context, 'Theme'),
        ),
        _row(
          icon: Icons.rate_review_rounded,
          title: 'Suggestion / Feedback',
          subtitle: 'Tell us what to improve',
          onTap: () => _soon(context, 'Feedback'),
        ),
        _row(
          icon: Icons.logout_rounded,
          title: 'Sign Out',
          subtitle: 'Logout from this device',
          danger: true,
          onTap: () async {
            await FirebaseAuth.instance.signOut();
            if (!context.mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SigninScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _accountCard(String name, String email) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: cardShadow(),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: kBlue,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'K',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Account Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final accent = danger ? const Color(0xFFE53935) : kBlue;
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
                color: danger ? const Color(0xFFFFE9E9) : kSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: accent),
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
                      color: danger ? accent : kText,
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