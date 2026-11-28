import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';


class _Network {
  final String name;
  final Color color;
  final String logo;

  const _Network(this.name, this.color, this.logo);
}

class AirtimeScreen extends StatefulWidget {
  const AirtimeScreen({super.key});

  @override
  State<AirtimeScreen> createState() => _AirtimeScreenState();
}

class _AirtimeScreenState extends State<AirtimeScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  int _selectedNetwork = 0;

  final List<_Network> _networks = const [
    _Network('MTN', Color(0xFFFFC107), 'assets/images/mtn.png'),
    _Network('Airtel', Color(0xFFE53935), 'assets/images/airtel.png'),
    _Network('Glo', Color(0xFF2EAD4B), 'assets/images/glo.png'),
    _Network('9mobile', Color(0xFF0B6B30), 'assets/images/9mobile.png'),
  ];

  // Common Nigerian prefixes. Please double-check this list before launch.
  final Map<String, List<String>> _prefixes = const {
    'MTN': [
      '0703', '0704', '0706', '0803', '0806', '0810', '0813', '0814',
      '0816', '0903', '0906', '0913', '0916',
    ],
    'Airtel': [
      '0701', '0708', '0802', '0808', '0812', '0901', '0902', '0904',
      '0907', '0912',
    ],
    'Glo': ['0705', '0805', '0807', '0811', '0815', '0905', '0915'],
    '9mobile': ['0809', '0817', '0818', '0908', '0909'],
  };

  final List<int> _quickAmounts = const [100, 200, 500, 1000];

  bool get _canBuy {
    final amount = int.tryParse(_amountController.text.trim());
    return _phoneController.text.length == 11 &&
        amount != null &&
        amount >= 50;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _detectNetwork(String phone) {
    if (phone.length < 4) return;
    final prefix = phone.substring(0, 4);
    for (int i = 0; i < _networks.length; i++) {
      final list = _prefixes[_networks[i].name]!;
      if (list.contains(prefix)) {
        _selectedNetwork = i;
        return;
      }
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _onContinue() {
    final phone = _phoneController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());

    final validPhone = RegExp(r'^0[789][01]\d{8}$').hasMatch(phone);
    if (!validPhone) {
      _showMessage('Enter a valid 11-digit phone number');
      return;
    }
    if (amount == null || amount < 50) {
      _showMessage('Minimum amount is ₦50');
      return;
    }

    _showConfirmSheet(phone, amount);
  }

  void _showConfirmSheet(String phone, int amount) {
    final network = _networks[_selectedNetwork];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Confirm purchase',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: kText,
                ),
              ),
              const SizedBox(height: 16),
              _summaryRow('Network', network.name),
              _summaryRow('Phone number', phone),
              _summaryRow('Amount', '₦$amount'),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Confirm',
                icon: Icons.lock_rounded,
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _showMessage('Demo only: no money was charged yet');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, color: kText),
          ),
        ],
      ),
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
              title: 'Buy Airtime',
              subtitle: 'Instant mobile top-up',
              icon: Icons.phone_android_rounded,
            ),
            const SizedBox(height: 18),
            const ServiceHero(
              tag: 'FAST TOP-UP',
              title: 'Airtime Recharge',
              subtitle: 'Buy airtime instantly for all major networks.',
              icon: Icons.phone_iphone_rounded,
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.cell_tower_rounded,
              title: 'Select Network',
              subtitle: 'Auto-detect works when you type number',
              child: _networkRow(),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.receipt_long_rounded,
              title: 'Recharge Details',
              subtitle: 'Enter recipient and amount',
              child: _detailsForm(),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Buy Airtime',
              icon: Icons.lock_rounded,
              onPressed: _canBuy ? _onContinue : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _networkRow() {
    return Row(
      children: List.generate(_networks.length, (i) => _networkTile(i)),
    );
  }

  Widget _networkTile(int i) {
    final network = _networks[i];
    final selected = i == _selectedNetwork;
    final isLast = i == _networks.length - 1;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedNetwork = i;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.only(right: isLast ? 0 : 10),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? kSoft : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? kBlue : kBlue.withValues(alpha: 0.12),
              width: 2,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        network.logo,
                        height: 44,
                        width: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return CircleAvatar(
                            radius: 22,
                            backgroundColor: network.color,
                            child: Text(
                              network.name[0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      network.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? kBlue : kText,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  top: -4,
                  right: 2,
                  child: Container(
                    height: 20,
                    width: 20,
                    decoration: const BoxDecoration(
                      color: kBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailsForm() {
    return Column(
      children: [
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
          onChanged: (value) {
            setState(() {
              _detectNetwork(value);
            });
          },
          decoration: softFieldDecoration('Phone Number', Icons.phone_android),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) {
            setState(() {});
          },
          decoration: softFieldDecoration('Amount', Icons.payments_outlined),
        ),
        const SizedBox(height: 14),
        Row(
          children: List.generate(_quickAmounts.length, (i) {
            final value = _quickAmounts[i];
            final selected = _amountController.text == '$value';
            final isLast = i == _quickAmounts.length - 1;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _amountController.text = '$value';
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: isLast ? 0 : 10),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: selected ? kBlue : kSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '₦$value',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : kBlue,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}