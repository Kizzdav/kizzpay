import 'package:flutter/material.dart';
import 'package:sign_in/screens/account_welcome_screen.dart';
import 'package:sign_in/services/pin_service.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});
  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _pin = '';
  bool _saving = false;
  static const _blue = Color(0xFF3168F5);
  static const _gold = Color(0xFFFFD166);

  void _add(String digit) { if (_pin.length < 4) setState(() => _pin += digit); }
  void _backspace() { if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1)); }

  Future<void> _continue() async {
    if (_pin.length != 4 || _saving) return;
    setState(() => _saving = true);
    try {
      await PinService.setPin(_pin);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AccountWelcomeScreen()), (_) => false);
    } catch (e) {
      debugPrint('Could not save KizzPay PIN: $e');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save your PIN. Please try again.')));
      }
    }
  }

  Widget _key(String value, {VoidCallback? onTap, IconData? icon}) => InkWell(
    onTap: _saving ? null : onTap, borderRadius: BorderRadius.circular(18),
    child: Container(height: 62, decoration: BoxDecoration(color: const Color(0xFF1A2545), borderRadius: BorderRadius.circular(18)),
      alignment: Alignment.center, child: icon != null ? Icon(icon, color: Colors.white, size: 25)
        : Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800))),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080D20),
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF101936), Color(0xFF080D20), Color(0xFF050916)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
        child: Column(children: [
          const Spacer(),
          const Text('Set your PIN', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('Choose 4 digits to approve your payments.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFA8B2D0), fontSize: 16)),
          const SizedBox(height: 34),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(
            width: 18, height: 18, margin: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(shape: BoxShape.circle, color: i < _pin.length ? _gold : Colors.transparent,
              border: Border.all(color: i < _pin.length ? _gold : const Color(0xFF8D9AB9), width: 2),
              boxShadow: i < _pin.length ? const [BoxShadow(color: Color(0x88FFD166), blurRadius: 12)] : null),
          ))),
          const SizedBox(height: 34),
          GridView.count(shrinkWrap: true, crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.45,
            children: [
              for (final n in ['1','2','3','4','5','6','7','8','9']) _key(n, onTap: () => _add(n)),
              const SizedBox.shrink(),
              _key('0', onTap: () => _add('0')),
              _key('', icon: Icons.backspace_outlined, onTap: _backspace),
            ]),
          const Spacer(),
          SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: _pin.length == 4 && !_saving ? _continue : null,
            style: ElevatedButton.styleFrom(backgroundColor: _blue, disabledBackgroundColor: _blue.withValues(alpha: .4), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: _saving ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)))),
        ]),
      )),
    ),
  );
}