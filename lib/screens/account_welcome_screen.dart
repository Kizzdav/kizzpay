import 'package:flutter/material.dart';
import 'package:sign_in/screens/home_screen.dart';
import 'package:sign_in/screens/biometric_setup_screen.dart';

class AccountWelcomeScreen extends StatelessWidget {
  const AccountWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D20),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        )),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
          child: Column(children: [
            const Spacer(),
            Container(
              width: 176, height: 176,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF5794FF), Color(0xFF2149D8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(48),
                boxShadow: const [BoxShadow(color: Color(0x663166F5), blurRadius: 40, offset: Offset(0, 18))],
              ),
              alignment: Alignment.center,
              child: const Text('K', style: TextStyle(color: Color(0xFFFFE38B), fontSize: 100, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 42),
            const Text('Welcome to\nKizzPay', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 32, height: 1.12, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            const Text('Your account is ready. Pay bills, buy airtime and data, and manage your wallet in one place.',
              textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFA8B2D0), fontSize: 16, height: 1.5)),
            const Spacer(),
            SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BiometricSetupScreen(destination: HomeScreen()))),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3168F5), foregroundColor: Colors.white, elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: const Text('Continue to KizzPay', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            )),
          ]),
        )),
      ),
    );
  }
}