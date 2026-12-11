import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/user_service.dart';
import 'package:sign_in/utils/app_colors.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  // Display-only code made from the user ID. Nothing is saved.
  String _code(String uid) {
    final part = uid.length >= 6 ? uid.substring(0, 6) : uid;
    return 'KIZZ${part.toUpperCase()}';
  }

  String _naira(int kobo) => '₦${(kobo / 100).toStringAsFixed(2)}';

  Future<void> _copy(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral code copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Please sign in')));
    }
    final code = _code(uid);

    return Scaffold(
      backgroundColor: cBg,
      body: SafeArea(
        child: StreamBuilder<UserProfile?>(
          stream: UserService.watch(uid),
          builder: (context, snapshot) {
            final profile = snapshot.data;
            final count = profile?.referralCount ?? 0;
            final earned = profile?.referralEarnedKobo ?? 0;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const ServiceHeader(
                  title: 'Refer & Earn',
                  subtitle: 'Invite friends to KizzPay',
                  icon: Icons.card_giftcard_rounded,
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [kBlue, kDarkBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR REFERRAL CODE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Copy code',
                  icon: Icons.copy_rounded,
                  onPressed: () => _copy(context, code),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _stat('Referrals', '$count')),
                    const SizedBox(width: 12),
                    Expanded(child: _stat('Earned', _naira(earned))),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Referral rewards are not active yet. Your code and '
                    'stats will start working when rewards go live.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cCard,
        borderRadius: BorderRadius.circular(22),
        boxShadow: cardShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: cText,
            ),
          ),
        ],
      ),
    );
  }
}