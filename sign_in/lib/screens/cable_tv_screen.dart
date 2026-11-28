import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';

class _Package {
  final String name;
  final int price;

  const _Package(this.name, this.price);
}

class _CardInfo {
  final String name;
  final String currentPackage;

  const _CardInfo(this.name, this.currentPackage);
}

class CableTvScreen extends StatefulWidget {
  const CableTvScreen({super.key});

  @override
  State<CableTvScreen> createState() => _CableTvScreenState();
}

class _CableTvScreenState extends State<CableTvScreen> {
  final TextEditingController _cardController = TextEditingController();

  int _selectedProvider = 0;
  int? _selectedPackage;
  bool _verifying = false;
  _CardInfo? _customer;

  final List<String> _providers = const ['DSTV', 'GOtv', 'StarTimes'];

  // Sample packages and prices only. Real ones come from your provider.
  final Map<String, List<_Package>> _packages = const {
    'DSTV': [
      _Package('DStv Movie Bundle Add-on E36', 4200),
      _Package('DStv Great Wall', 4560),
      _Package('DStv HDPVR Access Service', 7200),
      _Package('DStv Starter E36', 7200),
      _Package('DStv Starter Streaming', 7200),
      _Package('DStv French Touch', 8400),
      _Package('DStv French 11', 12960),
      _Package('DStv Select E36', 13200),
    ],
    'GOtv': [
      _Package('GOtv Smallie', 1900),
      _Package('GOtv Jinja', 3900),
      _Package('GOtv Jolli', 5800),
      _Package('GOtv Max', 8500),
    ],
    'StarTimes': [
      _Package('Nova', 1500),
      _Package('Basic', 2800),
      _Package('Smart', 3800),
      _Package('Classic', 5500),
    ],
  };

  String get _providerName => _providers[_selectedProvider];

  List<_Package> get _currentPackages => _packages[_providerName]!;

  bool get _verified => _customer != null;

  bool get _canVerify =>
      _cardController.text.length >= 10 && !_verifying && !_verified;

  bool get _canPay => _verified && _selectedPackage != null;

  // Identifies what was verified. If any part changes, the old result is invalid.
  String get _verifyKey => '$_selectedProvider|${_cardController.text}';

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // DEMO ONLY. The real version calls your backend, which asks the provider.
  Future<void> _verifyCard() async {
    final keyAtStart = _verifyKey;
    setState(() {
      _verifying = true;
    });

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    if (keyAtStart != _verifyKey) {
      setState(() {
        _verifying = false;
      });
      return;
    }

    setState(() {
      _verifying = false;
      _customer = const _CardInfo('DEMO CUSTOMER', 'Compact (due in 5 days)');
    });
  }

  void _onProviderChanged(int index) {
    setState(() {
      _selectedProvider = index;
      _selectedPackage = null;
      _customer = null;
    });
  }

  void _pickProvider() {
    showOptionSheet(
      context,
      title: 'Select provider',
      options: _providers,
      selected: _selectedProvider,
      icon: Icons.live_tv_rounded,
      onSelected: _onProviderChanged,
    );
  }

  void _onPay() {
    final customer = _customer;
    final packageIndex = _selectedPackage;
    if (customer == null) {
      _showMessage('Please verify the smartcard first');
      return;
    }
    if (packageIndex == null) {
      _showMessage('Please select a package');
      return;
    }

    final package = _currentPackages[packageIndex];
    showConfirmSheet(
      context,
      rows: {
        'Provider': _providerName,
        'Smartcard number': _cardController.text.trim(),
        'Customer': customer.name,
        'Package': package.name,
        'Amount': '₦${package.price}',
      },
      onConfirm: () => _showMessage('Demo only: no money was charged yet'),
    );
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
              title: 'TV Subscription',
              subtitle: 'DSTV, GOtv and StarTimes',
              icon: Icons.live_tv_rounded,
            ),
            const SizedBox(height: 18),
            const ServiceHero(
              tag: 'PAY TV',
              title: 'Cable Subscription',
              subtitle: 'Verify smartcard and activate your package instantly.',
              icon: Icons.tv_rounded,
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.tv_rounded,
              title: 'TV Provider',
              subtitle: 'Choose your cable provider',
              child: SelectRow(
                icon: Icons.live_tv_rounded,
                title: _providerName,
                subtitle: 'Cable service provider',
                onTap: _pickProvider,
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.verified_user_rounded,
              title: 'Smartcard Verification',
              subtitle: 'Verify customer before payment',
              child: _verificationSection(),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.subscriptions_rounded,
              title: 'Select Package',
              subtitle: _providerName,
              child: _packageGrid(),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Pay Subscription',
              icon: Icons.lock_rounded,
              onPressed: _canPay ? _onPay : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _verificationSection() {
    final customer = _customer;
    return Column(
      children: [
        TextField(
          controller: _cardController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
          onChanged: (_) {
            setState(() {
              _customer = null;
            });
          },
          decoration: softFieldDecoration(
            'Smartcard / IUC Number',
            Icons.credit_card_rounded,
          ),
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: _verifying
              ? 'Verifying...'
              : (_verified ? 'Smartcard Verified' : 'Verify Smartcard'),
          icon: _verified
              ? Icons.check_circle_rounded
              : Icons.verified_user_rounded,
          onPressed: _canVerify ? _verifyCard : null,
        ),
        if (customer != null) ...[
          const SizedBox(height: 14),
          _verifiedBox(customer),
        ],
      ],
    );
  }

  Widget _verifiedBox(_CardInfo customer) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F8EE),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Color(0xFF1DB954)),
              SizedBox(width: 8),
              Text(
                'Smartcard verified',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0B6B30),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _infoRow('Customer', customer.name),
          _infoRow('Current package', customer.currentPackage),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: kText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _packageGrid() {
    final packages = _currentPackages;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: packages.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        return _packageCard(packages[index], _selectedPackage == index, index);
      },
    );
  }

   Widget _packageCard(_Package package, bool selected, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPackage = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? kSoft : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? kBlue : kBlue.withValues(alpha: 0.12),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  height: 36,
                  width: 36,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: kSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.tv_rounded, color: kBlue, size: 20),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? kBlue : kBlue.withValues(alpha: 0.4),
                ),
              ],
            ),
            Text(
              package.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: kText,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _providerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: kBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '₦${package.price}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: kBlue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}