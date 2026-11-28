import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/kyc_service.dart';
import 'package:sign_in/utils/app_colors.dart';

const Color _green = Color(0xFF1DB954);

// Tells the user which level they need and offers to open the KYC page.
void showKycRequired(BuildContext context, int needed, String what) {
  final text = needed >= 3
      ? 'Selling gift cards needs Tier 3 (BVN verification).'
      : needed == 2
          ? '$what needs Tier 2 (NIN verification).'
          : '$what needs Tier 1 (email and phone verification).';

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Verify your account'),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Not now'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const KycScreen()),
            );
          },
          child: const Text('Verify now'),
        ),
      ],
    ),
  );
}

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    KycService.refresh();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _sendEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _sending = true;
    });
    try {
      await user.sendEmailVerification();
      if (!mounted) return;
      _message('Link sent to ${user.email}. Open it, then tap "I have verified".');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _message(
        e.code == 'too-many-requests'
            ? 'Too many requests. Please try again later.'
            : 'Could not send the link. Please try again.',
      );
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
    });
  }

  Future<void> _checkEmail() async {
    await KycService.refresh();
    if (!mounted) return;
    setState(() {});
    _message(
      KycService.emailVerified
          ? 'Email verified'
          : 'Not verified yet. Open the link in your email first.',
    );
  }

  Future<void> _verifyPhone() async {
    if (kIsWeb) {
      _message('Phone verification works in the Android app, not the browser.');
      return;
    }
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => const _PhoneSheet(),
    );
    if (!mounted) return;
    if (ok == true) {
      setState(() {});
      _message('Phone number verified');
    }
  }

  void _openIdSheet({required bool bvn}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => _IdSheet(bvn: bvn),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: KycService.tier,
          builder: (context, tier, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const ServiceHeader(
                  title: 'KYC Verification',
                  subtitle: 'Unlock more with each level',
                  icon: Icons.verified_user_rounded,
                ),
                const SizedBox(height: 18),
                _levelBanner(tier),
                const SizedBox(height: 18),
                SectionCard(
                  icon: Icons.contact_mail_rounded,
                  title: 'Tier 1 - Contact',
                  subtitle: 'Unlocks all services except gift cards',
                  child: _tier1(tier),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  icon: Icons.badge_rounded,
                  title: 'Tier 2 - NIN',
                  subtitle: 'Unlocks buying gift cards',
                  child: _levelAction(
                    tier: tier,
                    level: 2,
                    label: 'Verify NIN',
                    onTap: () => _openIdSheet(bvn: false),
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  icon: Icons.account_balance_rounded,
                  title: 'Tier 3 - BVN',
                  subtitle: 'Full access: buy and sell gift cards',
                  child: _levelAction(
                    tier: tier,
                    level: 3,
                    label: 'Verify BVN',
                    onTap: () => _openIdSheet(bvn: true),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _levelBanner(int tier) {
    const unlocks = [
      'Verify your email and phone number to start using services.',
      'You can use all services except gift cards.',
      'You can now buy gift cards.',
      'Full access: you can buy and sell gift cards.',
    ];

    return Container(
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
            'YOUR LEVEL',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tier == 0 ? 'Not verified' : 'Tier $tier',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            unlocks[tier.clamp(0, 3)],
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _tier1(int tier) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Column(
      children: [
        _contactRow(
          icon: Icons.email_outlined,
          title: 'Email',
          value: email,
          done: KycService.emailVerified,
          actions: [
            _smallButton(
              _sending ? 'Sending...' : 'Send link',
              _sending ? null : _sendEmail,
            ),
            _smallButton('I have verified', _checkEmail),
          ],
        ),
        _contactRow(
          icon: Icons.phone_android_rounded,
          title: 'Phone number',
          value: KycService.phoneVerified
              ? KycService.phoneNumber
              : 'Not verified',
          done: KycService.phoneVerified,
          actions: [_smallButton('Verify phone', _verifyPhone)],
        ),
        if (tier >= 1) _doneBox('Tier 1 verified'),
      ],
    );
  }

  Widget _contactRow({
    required IconData icon,
    required String title,
    required String value,
    required bool done,
    required List<Widget> actions,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: kBlue),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                done ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                color: done ? _green : Colors.orange,
              ),
            ],
          ),
          if (!done && actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }

  Widget _smallButton(String label, VoidCallback? onTap) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: enabled ? kBlue : kBlue.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _levelAction({
    required int tier,
    required int level,
    required String label,
    required VoidCallback onTap,
  }) {
    if (tier >= level) return _doneBox('Tier $level verified');

    final unlocked = tier >= level - 1;
    return Column(
      children: [
        if (!unlocked)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Complete Tier ${level - 1} first.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        PrimaryButton(
          label: label,
          icon: Icons.verified_user_rounded,
          onPressed: unlocked ? onTap : null,
        ),
      ],
    );
  }

  Widget _doneBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F8EE),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: _green),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF0B6B30),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ phone sheet

class _PhoneSheet extends StatefulWidget {
  const _PhoneSheet();

  @override
  State<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends State<_PhoneSheet> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  String? _verificationId;
  int? _resendToken;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String _friendly(FirebaseAuthException e) {
    debugPrint('phone auth error: ${e.code} ${e.message}');
    switch (e.code) {
      case 'invalid-phone-number':
        return 'That phone number is not valid.';
      case 'invalid-verification-code':
        return 'That code is wrong. Check it and try again.';
      case 'session-expired':
      case 'code-expired':
        return 'The code expired. Request a new one.';
      case 'credential-already-in-use':
      case 'account-exists-with-different-credential':
        return 'This phone number is already used by another account.';
      case 'provider-already-linked':
        return 'A phone number is already linked to this account.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a while and try again.';
      case 'quota-exceeded':
        return 'SMS limit reached. Try again later.';
      case 'operation-not-allowed':
        return 'Phone sign-in is not turned on for this app yet.';
      case 'app-not-authorized':
      case 'missing-client-identifier':
      case 'invalid-app-credential':
        return 'This app is not set up for phone verification yet. Check the SHA keys in Firebase.';
      default:
        return 'Could not verify the phone number (${e.code}).';
    }
  }

  Future<void> _sendCode() async {
    final local = _phoneController.text.trim();
    if (!RegExp(r'^0[789][01]\d{8}$').hasMatch(local)) {
      setState(() {
        _error = 'Enter a valid 11-digit phone number';
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+234${local.substring(1)}',
        timeout: const Duration(seconds: 60),
        forceResendingToken: _resendToken,
        verificationCompleted: (credential) async {
          // Android may read the SMS by itself.
          await _link(credential);
        },
        verificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _busy = false;
            _error = _friendly(e);
          });
        },
        codeSent: (id, token) {
          if (!mounted) return;
          setState(() {
            _verificationId = id;
            _resendToken = token;
            _busy = false;
          });
        },
        codeAutoRetrievalTimeout: (id) {
          _verificationId = id;
        },
      );
    } catch (e) {
      debugPrint('verifyPhoneNumber failed: $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not send the code. Please try again.';
      });
    }
  }

  Future<void> _verifyCode() async {
    final id = _verificationId;
    final code = _codeController.text.trim();
    if (id == null) return;
    if (code.length != 6) {
      setState(() {
        _error = 'Enter the 6-digit code';
      });
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: id,
      smsCode: code,
    );
    await _link(credential);
  }

  Future<void> _link(PhoneAuthCredential credential) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (mounted) {
      setState(() {
        _busy = true;
        _error = null;
      });
    }
    try {
      await user.linkWithCredential(credential);
      await KycService.refresh();
      if (!mounted) return;
      Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _friendly(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final codeStage = _verificationId != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verify phone number',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            codeStage
                ? 'We sent a 6-digit code to ${_phoneController.text.trim()}.'
                : 'We will text you a 6-digit code.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          if (!codeStage)
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              decoration: softFieldDecoration(
                '08012345678',
                Icons.phone_android_rounded,
              ),
            )
          else
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: softFieldDecoration(
                '6-digit code',
                Icons.sms_rounded,
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: _busy
                ? 'Please wait...'
                : (codeStage ? 'Verify' : 'Send code'),
            icon: Icons.lock_rounded,
            onPressed: _busy ? null : (codeStage ? _verifyCode : _sendCode),
          ),
          if (codeStage) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _busy ? null : _sendCode,
                  child: const Text('Resend code'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                          setState(() {
                            _verificationId = null;
                            _codeController.clear();
                            _error = null;
                          });
                        },
                  child: const Text('Change number'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// -------------------------------------------------------- NIN / BVN sheet

class _IdSheet extends StatefulWidget {
  final bool bvn;

  const _IdSheet({required this.bvn});

  @override
  State<_IdSheet> createState() => _IdSheetState();
}

class _IdSheetState extends State<_IdSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _consent = false;
  bool _hidden = true;

  String get _name => widget.bvn ? 'BVN' : 'NIN';

  bool get _ready => _controller.text.length == 11 && _consent;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    // The number is deliberately not saved or printed anywhere.
    // The live version sends it over a secure connection to your backend,
    // which calls the identity provider and then sets the user's tier.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Demo only: $_name verification is not connected yet. Nothing was sent or saved.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verify your $_name',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.bvn
                ? 'Enter your 11-digit BVN to unlock full access.'
                : 'Enter your 11-digit NIN to unlock gift card purchases.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            obscureText: _hidden,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            onChanged: (_) {
              setState(() {});
            },
            decoration: softFieldDecoration(
              'Your 11-digit $_name',
              Icons.numbers_rounded,
            ).copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: kText,
                ),
                onPressed: () {
                  setState(() {
                    _hidden = !_hidden;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _consent,
                activeColor: kBlue,
                onChanged: (v) {
                  setState(() {
                    _consent = v ?? false;
                  });
                },
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'I agree that KizzPay may check this number with an approved identity provider to confirm who I am.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Submit $_name',
            icon: Icons.lock_rounded,
            onPressed: _ready ? _submit : null,
          ),
        ],
      ),
    );
  }
}