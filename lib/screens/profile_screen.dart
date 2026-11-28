import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/user_service.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/utils/format.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  UserProfile? _profile;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await user.reload();
      final profile = await UserService.fetch(user.uid);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _nameController.text = profile?.name ?? '';
        _phoneController.text = profile?.phone ?? '';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      _message('Could not load your profile');
    }
  }

  bool get _changed {
    final p = _profile;
    if (p == null) return false;
    return _nameController.text.trim() != p.name ||
        _phoneController.text.trim() != p.phone;
  }

  bool get _valid {
    final phone = _phoneController.text.trim();
    final phoneOk = phone.isEmpty || RegExp(r'^0[789][01]\d{8}$').hasMatch(phone);
    return _nameController.text.trim().isNotEmpty &&
        _nameController.text.trim().length <= 40 &&
        phoneOk;
  }

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _saving = true;
    });
    try {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();
      await UserService.updateProfile(user.uid, name: name, phone: phone);
      await user.updateDisplayName(name);
      final fresh = await UserService.fetch(user.uid);
      if (!mounted) return;
      setState(() {
        _profile = fresh;
        _saving = false;
      });
      _message('Profile updated');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
      _message('Could not save. Please try again.');
    }
  }

  Future<void> _sendVerification() async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      await user?.sendEmailVerification();
      if (!mounted) return;
      _message('Verification link sent to ${user?.email}');
    } catch (e) {
      if (!mounted) return;
      _message('Could not send the link. Try again later.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = _nameController.text.trim();

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const ServiceHeader(
              title: 'My Profile',
              subtitle: 'Your account details',
              icon: Icons.person_rounded,
            ),
            const SizedBox(height: 18),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              _avatarCard(name, user?.email ?? ''),
              const SizedBox(height: 18),
              SectionCard(
                icon: Icons.badge_outlined,
                title: 'Personal Details',
                subtitle: 'Update your name and phone number',
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: softFieldDecoration(
                        'Full name',
                        Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: softFieldDecoration(
                        'Phone number',
                        Icons.phone_android_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: _saving ? 'Saving...' : 'Save Changes',
                      icon: Icons.check_circle_rounded,
                      onPressed: (_changed && _valid && !_saving) ? _save : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionCard(
                icon: Icons.verified_user_rounded,
                title: 'Account',
                subtitle: 'Your sign-in and account information',
                child: _accountRows(user),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _avatarCard(String name, String email) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: cardShadow(),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: kBlue,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'K',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name.isEmpty ? 'Your name' : name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          const SizedBox(height: 2),
          Text(email, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _accountRows(User? user) {
    final verified = user?.emailVerified ?? false;
    final uid = user?.uid ?? '';

    return Column(
      children: [
        _row('Member since', fullDate(_profile?.createdAt)),
        _rowWidget(
          'Email',
          verified
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 18, color: Color(0xFF1DB954)),
                    SizedBox(width: 6),
                    Text(
                      'Verified',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1DB954),
                      ),
                    ),
                  ],
                )
              : GestureDetector(
                  onTap: _sendVerification,
                  child: const Text(
                    'Not verified. Send link',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kBlue,
                    ),
                  ),
                ),
        ),
        _rowWidget(
          'Account ID',
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                uid.length > 8 ? '${uid.substring(0, 8)}...' : uid,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: kText,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: uid));
                  _message('Account ID copied');
                },
                child: const Icon(Icons.copy_rounded, size: 18, color: kBlue),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return _rowWidget(
      label,
      Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w700, color: kText),
      ),
    );
  }

  Widget _rowWidget(String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          value,
        ],
      ),
    );
  }
}