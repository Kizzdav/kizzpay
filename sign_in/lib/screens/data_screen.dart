import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/utils/app_colors.dart';

class _Network {
  final String name;
  final Color color;
  final String logo;

  const _Network(this.name, this.color, this.logo);
}

class _Plan {
  final String size;
  final String validity;
  final int price;

  const _Plan(this.size, this.validity, this.price);
}

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final TextEditingController _phoneController = TextEditingController();
  int _selectedNetwork = 0;
  int? _selectedPlan;

  final List<_Network> _networks = const [
    _Network('MTN', Color(0xFFFFC107), 'assets/images/mtn.png'),
    _Network('Airtel', Color(0xFFE53935), 'assets/images/airtel.png'),
    _Network('Glo', Color(0xFF2EAD4B), 'assets/images/glo.png'),
    _Network('9mobile', Color(0xFF0B6B30), 'assets/images/9mobile.png'),
  ];

  // Sample plans only. Real plans and prices come from your VTU provider.
  final Map<String, List<_Plan>> _plans = const {
    'MTN': [
      _Plan('500MB', '7 days', 500),
      _Plan('1GB', '30 days', 800),
      _Plan('2GB', '30 days', 1500),
      _Plan('5GB', '30 days', 3500),
    ],
    'Airtel': [
      _Plan('750MB', '14 days', 600),
      _Plan('1.5GB', '30 days', 1000),
      _Plan('3GB', '30 days', 1800),
      _Plan('10GB', '30 days', 4000),
    ],
    'Glo': [
      _Plan('1GB', '14 days', 500),
      _Plan('2.5GB', '30 days', 1000),
      _Plan('5GB', '30 days', 2000),
      _Plan('10GB', '30 days', 3000),
    ],
    '9mobile': [
      _Plan('1GB', '30 days', 800),
      _Plan('2GB', '30 days', 1200),
      _Plan('4.5GB', '30 days', 2000),
      _Plan('11GB', '30 days', 4000),
    ],
  };

  List<_Plan> get _currentPlans => _plans[_networks[_selectedNetwork].name]!;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _onContinue() {
    final phone = _phoneController.text.trim();

    final validPhone = RegExp(r'^0[789][01]\d{8}$').hasMatch(phone);
    if (!validPhone) {
      _showMessage('Enter a valid 11-digit phone number');
      return;
    }
    if (_selectedPlan == null) {
      _showMessage('Please select a data plan');
      return;
    }

    _showConfirmSheet(phone, _currentPlans[_selectedPlan!]);
  }

  void _showConfirmSheet(String phone, _Plan plan) {
    final network = _networks[_selectedNetwork];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              _summaryRow('Data plan', '${plan.size} (${plan.validity})'),
              _summaryRow('Price', '₦${plan.price}'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _showMessage('Demo only: no money was charged yet');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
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
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: kText,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kText),
        title: const Text(
          'Buy Data',
          style: TextStyle(color: kText, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _label('Select network'),
          const SizedBox(height: 10),
          _networkSelector(),
          const SizedBox(height: 22),
          _label('Phone number'),
          const SizedBox(height: 10),
          _phoneField(),
          const SizedBox(height: 22),
          _label('Select data plan'),
          const SizedBox(height: 10),
          _planGrid(),
          const SizedBox(height: 28),
          _continueButton(),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: kText,
      ),
    );
  }

  Widget _networkSelector() {
    return Row(
      children: List.generate(_networks.length, (i) {
        final network = _networks[i];
        final selected = i == _selectedNetwork;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedNetwork = i;
                _selectedPlan = null;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: i == _networks.length - 1 ? 0 : 10),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? kBlue : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ClipOval(
                    child: Image.asset(
                      network.logo,
                      height: 38,
                      width: 38,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return CircleAvatar(
                          radius: 19,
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
                  const SizedBox(height: 6),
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
          ),
        );
      }),
    );
  }

  Widget _phoneField() {
    return TextField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      decoration: InputDecoration(
        hintText: '08012345678',
        prefixIcon: const Icon(Icons.phone_outlined, color: kBlue),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _planGrid() {
    final plans = _currentPlans;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: plans.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.7,
      ),
      itemBuilder: (context, index) {
        final plan = plans[index];
        final selected = _selectedPlan == index;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedPlan = index;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? kBlue : Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  plan.size,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : kText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  plan.validity,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white70 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '₦${plan.price}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : kBlue,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _continueButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _onContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: kBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Continue',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}