import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/pin_widgets.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/pin_service.dart';
import 'package:sign_in/utils/app_colors.dart';

class PaymentSecurityScreen extends StatefulWidget {
  const PaymentSecurityScreen({super.key});

  @override
  State<PaymentSecurityScreen> createState() => _PaymentSecurityScreenState();
}

class _PaymentSecurityScreenState extends State<PaymentSecurityScreen> {
  bool _hasPin = false;
  bool _bioOn = false;
  bool _bioAvailable = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hasPin = await PinService.hasPin();
    final bioOn = await PinService.biometricEnabled();
    final bioAvailable = await PinService.biometricAvailable();
    if (!mounted) return;
    setState(() {
      _hasPin = hasPin;
      _bioOn = bioOn;
      _bioAvailable = bioAvailable;
      _loading = false;
    });
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _createOrChangePin() async {
    final changing = _hasPin;

    if (changing) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => PinPage(
            title: 'Current PIN',
            subtitle: 'Enter your current PIN to continue',
            onSubmit: checkPinMessage,
          ),
        ),
      );
      if (ok != true || !mounted) return;
    }

    final created = await createPinFlow(context);
    if (!mounted) return;
    if (created) {
      _message(changing ? 'PIN changed' : 'PIN created');
    }
    await _load();
  }

  Future<void> _toggleBiometric(bool on) async {
    if (on) {
      if (!_hasPin) {
        _message('Create a transaction PIN first');
        return;
      }
      final ok = await PinService.authenticateBiometric(
        'Confirm to turn on fingerprint',
      );
      if (!ok) {
        if (mounted) {
          _message(
            'Could not verify your fingerprint. Make sure one is set up on this phone.',
          );
        }
        return;
      }
    }
    await PinService.setBiometricEnabled(on);
    if (!mounted) return;
    setState(() {
      _bioOn = on;
    });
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
              title: 'Payment Settings',
              subtitle: 'Manage transaction security',
              icon: Icons.lock_rounded,
            ),
            const SizedBox(height: 18),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              SectionCard(
                icon: Icons.password_rounded,
                title: 'Transaction PIN',
                subtitle: _hasPin
                    ? 'Your PIN is set'
                    : 'Create a 4-digit PIN to protect payments',
                child: PrimaryButton(
                  label: _hasPin ? 'Change PIN' : 'Create PIN',
                  icon: Icons.pin_rounded,
                  onPressed: _createOrChangePin,
                ),
              ),
              const SizedBox(height: 18),
              SectionCard(
                icon: Icons.fingerprint_rounded,
                title: 'Fingerprint',
                subtitle: 'Confirm payments with your fingerprint',
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _bioAvailable
                            ? (_bioOn ? 'Turned on' : 'Turned off')
                            : (kIsWeb
                                ? 'Not available in the browser'
                                : 'No fingerprint set up on this phone'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: kText,
                        ),
                      ),
                    ),
                    Switch(
                      value: _bioOn,
                      onChanged: _bioAvailable ? _toggleBiometric : null,
                      activeTrackColor: kBlue,
                      thumbColor: WidgetStateProperty.all(Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}