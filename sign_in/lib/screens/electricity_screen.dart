import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';

class _MeterInfo {
  final String name;
  final String address;

  const _MeterInfo(this.name, this.address);
}

class ElectricityScreen extends StatefulWidget {
  const ElectricityScreen({super.key});

  @override
  State<ElectricityScreen> createState() => _ElectricityScreenState();
}

class _ElectricityScreenState extends State<ElectricityScreen> {
  final TextEditingController _meterController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _isPrepaid = true;
  int _selectedDisco = 0;
  bool _verifying = false;
  _MeterInfo? _customer;

  final List<String> _discos = const [
    'Ikeja Electric',
    'Eko Electric',
    'Abuja Electric',
    'Ibadan Electric',
    'Enugu Electric',
    'Port Harcourt',
    'Kano Electric',
    'Kaduna Electric',
  ];

  final List<int> _quickAmounts = const [1000, 2000, 5000, 10000];

  // Sample value. The real minimum depends on the DisCo and your provider.
  static const int _minAmount = 1000;

  bool get _verified => _customer != null;

  bool get _canVerify =>
      _meterController.text.length >= 11 && !_verifying && !_verified;

  bool get _canPay {
    final amount = int.tryParse(_amountController.text.trim());
    return _verified && amount != null && amount >= _minAmount;
  }

  // Identifies what was verified. If any part changes, the old result is invalid.
  String get _verifyKey =>
      '$_selectedDisco|$_isPrepaid|${_meterController.text}';

  @override
  void dispose() {
    _meterController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // DEMO ONLY. The real version calls your backend, which asks the provider.
  Future<void> _verifyMeter() async {
    final keyAtStart = _verifyKey;
    setState(() {
      _verifying = true;
    });

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // The user changed something while we waited, so drop this result.
    if (keyAtStart != _verifyKey) {
      setState(() {
        _verifying = false;
      });
      return;
    }

    setState(() {
      _verifying = false;
      _customer = const _MeterInfo('DEMO CUSTOMER', '12 Sample Street, Lagos');
    });
  }

  void _onPay() {
    final amount = int.tryParse(_amountController.text.trim());
    final customer = _customer;
    if (customer == null) {
      _showMessage('Please verify the meter first');
      return;
    }
    if (amount == null || amount < _minAmount) {
      _showMessage('Minimum payment is ₦$_minAmount');
      return;
    }

    showConfirmSheet(
      context,
      rows: {
        'Company': _discos[_selectedDisco],
        'Meter type': _isPrepaid ? 'Prepaid' : 'Postpaid',
        'Meter number': _meterController.text.trim(),
        'Customer': customer.name,
        'Amount': '₦$amount',
      },
      onConfirm: () => _showMessage('Demo only: no money was charged yet'),
    );
  }

  void _pickDisco() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 8, 8, 12),
                child: Text(
                  'Select company',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kText,
                  ),
                ),
              ),
              ...List.generate(_discos.length, (i) {
                final selected = i == _selectedDisco;
                return ListTile(
                  leading: const Icon(Icons.apartment_rounded, color: kBlue),
                  title: Text(
                    _discos[i],
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kText,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_circle_rounded, color: kBlue)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _selectedDisco = i;
                      _customer = null;
                    });
                  },
                );
              }),
            ],
          ),
        );
      },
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
              title: 'Electricity Bill',
              subtitle: 'Prepaid and postpaid meter',
              icon: Icons.bolt_rounded,
            ),
            const SizedBox(height: 18),
            const ServiceHero(
              tag: 'POWER BILL',
              title: 'Electricity Payment',
              subtitle: 'Verify meter, confirm details and pay securely.',
              icon: Icons.bolt_rounded,
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.apartment_rounded,
              title: 'Provider Details',
              subtitle: 'Choose electricity company and meter type',
              child: _providerSection(),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.verified_user_rounded,
              title: 'Meter Verification',
              subtitle: 'Confirm customer details before payment',
              child: _verificationSection(),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.payments_outlined,
              title: 'Payment Amount',
              subtitle: 'Minimum payment is ₦$_minAmount',
              child: _amountSection(),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Pay Electricity',
              icon: Icons.lock_rounded,
              onPressed: _canPay ? _onPay : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _providerSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickDisco,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: kBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.apartment_rounded, color: kBlue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _discos[_selectedDisco],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: kText,
                        ),
                      ),
                      Text(
                        'Electricity company',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _typePill('Prepaid', true),
            const SizedBox(width: 12),
            _typePill('Postpaid', false),
          ],
        ),
      ],
    );
  }

  Widget _typePill(String text, bool prepaid) {
    final selected = _isPrepaid == prepaid;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isPrepaid = prepaid;
            _customer = null;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? kBlue : kSoft,
            borderRadius: BorderRadius.circular(18),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: kBlue.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : kText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _verificationSection() {
    final customer = _customer;
    return Column(
      children: [
        TextField(
          controller: _meterController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(13),
          ],
          onChanged: (_) {
            setState(() {
              _customer = null;
            });
          },
          decoration: softFieldDecoration('Meter Number', Icons.speed_rounded),
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: _verifying
              ? 'Verifying...'
              : (_verified ? 'Meter Verified' : 'Verify Meter'),
          icon: _verified
              ? Icons.check_circle_rounded
              : Icons.verified_user_rounded,
          onPressed: _canVerify ? _verifyMeter : null,
        ),
        if (customer != null) ...[
          const SizedBox(height: 14),
          _verifiedBox(customer),
        ],
      ],
    );
  }

  Widget _verifiedBox(_MeterInfo customer) {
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
                'Meter verified',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0B6B30),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _infoRow('Customer', customer.name),
          _infoRow('Address', customer.address),
          _infoRow('Meter type', _isPrepaid ? 'Prepaid' : 'Postpaid'),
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
          const SizedBox(width: 12),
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

  Widget _amountSection() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: _verified ? 1 : 0.45,
      child: IgnorePointer(
        ignoring: !_verified,
        child: Column(
          children: [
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
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? kBlue : kSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '₦$value',
                        style: TextStyle(
                          fontSize: 13,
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
        ),
      ),
    );
  }
}