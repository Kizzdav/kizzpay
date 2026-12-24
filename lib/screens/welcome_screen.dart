import 'package:flutter/material.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/screens/signup_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pages = PageController();
  int _index = 0;
  static const _blue = Color(0xFF3168F5);
  static const _gold = Color(0xFFFFD166);
  static const _muted = Color(0xFFA8B2D0);

  final List<_IntroPage> _items = const [
    _IntroPage(title: 'Pay bills\nin a few taps', body: 'Buy airtime and data, pay for electricity and TV, and shop digital services.', icon: Icons.grid_view_rounded, chips: ['Airtime', 'Data', 'Electricity', 'Gift cards']),
    _IntroPage(title: 'Your money,\none wallet', body: 'Keep your KizzPay wallet close and manage your everyday payments in one place.', icon: Icons.account_balance_wallet_rounded, chips: ['Wallet', 'Payments', 'History']),
    _IntroPage(title: 'Safe and\nsecure', body: 'Protect your account with secure sign-in, a transaction PIN and fingerprint authentication.', icon: Icons.shield_rounded, chips: ['Fingerprint', '4-digit PIN', 'Account security']),
  ];

  @override
  void dispose() { _pages.dispose(); super.dispose(); }

  void _next() {
    if (_index == _items.length - 1) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_index];
    return Scaffold(
      backgroundColor: const Color(0xFF080D20),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        )),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(children: [
            Row(children: [
              const Text('KizzPay', style: TextStyle(color: Color(0xFF8AB3FF), fontSize: 20, fontWeight: FontWeight.w900)),
              const Spacer(),
              TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                child: const Text('Skip', style: TextStyle(color: _muted))),
            ]),
            Expanded(child: PageView.builder(
              controller: _pages, itemCount: _items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) {
                final page = _items[i];
                return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 250, height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [_blue.withValues(alpha: .35), Colors.transparent]),
                    ),
                    child: Center(child: Container(
                      width: 174, height: 174,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF5794FF), Color(0xFF2149D8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(48),
                        boxShadow: const [BoxShadow(color: Color(0x663166F5), blurRadius: 34, offset: Offset(0, 16))],
                      ),
                      child: Icon(page.icon, color: _gold, size: 92),
                    )),
                  ),
                  const SizedBox(height: 30),
                  Align(alignment: Alignment.centerLeft, child: Text(page.title,
                    style: const TextStyle(color: Colors.white, fontSize: 34, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -.7))),
                  const SizedBox(height: 14),
                  Align(alignment: Alignment.centerLeft, child: Text(page.body,
                    style: const TextStyle(color: _muted, fontSize: 16, height: 1.5))),
                  const SizedBox(height: 22),
                  Wrap(spacing: 9, runSpacing: 9, children: page.chips.map((label) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(color: const Color(0xFF172344), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFF344268))),
                    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  )).toList()),
                ]);
              },
            )),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_items.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 220), margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _index ? 28 : 8, height: 8,
              decoration: BoxDecoration(color: i == _index ? _gold : const Color(0xFF344268), borderRadius: BorderRadius.circular(20)),
            ))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
              onPressed: _next, style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white, elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: Text(_index == _items.length - 1 ? 'Get started' : 'Next', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            )),
            const SizedBox(height: 10),
            TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SigninScreen())),
              child: const Text('I already have an account', style: TextStyle(color: Color(0xFF8AB3FF), fontWeight: FontWeight.w800))),
          ]),
        )),
      ),
    );
  }
}

class _IntroPage {
  const _IntroPage({required this.title, required this.body, required this.icon, required this.chips});
  final String title, body;
  final IconData icon;
  final List<String> chips;
}