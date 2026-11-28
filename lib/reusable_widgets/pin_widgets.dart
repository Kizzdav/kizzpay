import 'package:flutter/material.dart';
import 'package:sign_in/services/pin_service.dart';
import 'package:sign_in/utils/app_colors.dart';

// Returns an error message, or null when the PIN is correct.
Future<String?> checkPinMessage(String pin) async {
  final locked = await PinService.lockRemaining();
  if (locked != null) {
    return 'Too many attempts. Try again in ${locked.inMinutes + 1} min.';
  }

  final ok = await PinService.verifyPin(pin);
  if (ok) return null;

  final lockedNow = await PinService.lockRemaining();
  if (lockedNow != null) {
    return 'Too many attempts. Locked for ${lockedNow.inMinutes + 1} min.';
  }

  final left = await PinService.attemptsLeft();
  return 'Wrong PIN. $left ${left == 1 ? 'attempt' : 'attempts'} left.';
}

// Opens the "create a PIN" screen. True when a PIN was saved.
Future<bool> createPinFlow(BuildContext context) async {
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (context) => PinPage(
        title: 'Create PIN',
        subtitle: 'Choose a 4-digit transaction PIN',
        confirmEntry: true,
        onSubmit: (pin) async {
          await PinService.setPin(pin);
          return null;
        },
      ),
    ),
  );
  return result == true;
}

// The one gate every payment goes through. True means "go ahead".
Future<bool> authorizeTransaction(BuildContext context) async {
  // 1. No PIN yet: ask the user to create one.
  if (!await PinService.hasPin()) {
    if (!context.mounted) return false;
    final create = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Set a transaction PIN'),
        content: const Text('Create a 4-digit PIN to protect your payments.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Create PIN'),
          ),
        ],
      ),
    );
    if (create != true || !context.mounted) return false;
    return createPinFlow(context);
  }

  // 2. Locked after too many wrong tries.
  final locked = await PinService.lockRemaining();
  if (locked != null) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Too many wrong attempts. Try again in ${locked.inMinutes + 1} min.',
        ),
      ),
    );
    return false;
  }

  // 3. Fingerprint first, when the user turned it on.
  if (await PinService.biometricEnabled() &&
      await PinService.biometricAvailable()) {
    final ok = await PinService.authenticateBiometric('Confirm this payment');
    if (ok) return true;
  }

  // 4. Otherwise (or if the fingerprint fails), ask for the PIN.
  if (!context.mounted) return false;
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (context) => PinPage(
        title: 'Enter PIN',
        subtitle: 'Confirm this payment with your PIN',
        onSubmit: checkPinMessage,
      ),
    ),
  );
  return result == true;
}

class PinPage extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool confirmEntry;
  final Future<String?> Function(String pin) onSubmit;

  const PinPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onSubmit,
    this.confirmEntry = false,
  });

  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> {
  static const int _length = 4;

  String _pin = '';
  String? _first;
  String? _error;
  bool _busy = false;

  bool get _confirming => widget.confirmEntry && _first != null;

  void _add(String digit) {
    if (_busy || _pin.length >= _length) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == _length) {
      _complete();
    }
  }

  void _back() {
    if (_busy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _complete() async {
    final pin = _pin;

    if (widget.confirmEntry) {
      if (_first == null) {
        setState(() {
          _first = pin;
          _pin = '';
        });
        return;
      }
      if (_first != pin) {
        setState(() {
          _first = null;
          _pin = '';
          _error = 'PINs do not match. Start again.';
        });
        return;
      }
    }

    setState(() {
      _busy = true;
    });
    final error = await widget.onSubmit(pin);
    if (!mounted) return;

    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _pin = '';
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context, false),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: kText,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                height: 64,
                width: 64,
                decoration: const BoxDecoration(
                  color: kSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded, color: kBlue, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                _confirming ? 'Confirm your PIN' : widget.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: kText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _confirming ? 'Enter the same PIN again' : widget.subtitle,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              _dots(),
              const SizedBox(height: 12),
              SizedBox(
                height: 20,
                child: Text(
                  _error ?? '',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              _pad(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_length, (i) {
        final filled = i < _pin.length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          height: 16,
          width: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? kBlue : kBlue.withValues(alpha: 0.15),
          ),
        );
      }),
    );
  }

  Widget _pad() {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        for (final row in rows)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [for (final d in row) _digit(d)],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 72, height: 84),
            _digit('0'),
            _keyShell(
              onTap: _back,
              child: const Icon(Icons.backspace_outlined, color: kText),
            ),
          ],
        ),
      ],
    );
  }

  Widget _digit(String d) {
    return _keyShell(
      onTap: () => _add(d),
      child: Text(
        d,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
    );
  }

  Widget _keyShell({required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 72,
        width: 72,
        margin: const EdgeInsets.symmetric(vertical: 6),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: kSoft,
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}