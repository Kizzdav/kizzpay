import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/network_selector.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';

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

  List<_Plan> get _currentPlans => _plans[kNetworks[_selectedNetwork].name]!;

  bool get _canBuy =>
      _phoneController.text.length == 11 && _selectedPlan != null;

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

  void _onNetworkChanged(int index) {
    setState(() {
      _selectedNetwork = index;
      _selectedPlan = null;
    });
  }

  void _onPhoneChanged(String value) {
    final detected = detectNetworkIndex(value);
    setState(() {
      if (detected != null && detected != _selectedNetwork) {
        _selectedNetwork = detected;
        _selectedPlan = null;
      }
    });
  }

  void _onContinue() {
    final phone = _phoneController.text.trim();

    final validPhone = RegExp(r'^0[789][01]\d{8}$').hasMatch(phone);
    if (!validPhone) {
      _showMessage('Enter a valid 11-digit phone number');
      return;
    }
    final planIndex = _selectedPlan;
    if (planIndex == null) {
      _showMessage('Please select a data plan');
      return;
    }

    final plan = _currentPlans[planIndex];
    showConfirmSheet(
      context,
      rows: {
        'Network': kNetworks[_selectedNetwork].name,
        'Phone number': phone,
        'Data plan': '${plan.size} (${plan.validity})',
        'Price': '₦${plan.price}',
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
              title: 'Buy Data',
              subtitle: 'Affordable data bundles',
              icon: Icons.language_rounded,
            ),
            const SizedBox(height: 18),
            const ServiceHero(
              tag: 'DATA DEALS',
              title: 'Data Bundles',
              subtitle: 'Stay connected with plans for every network.',
              icon: Icons.wifi_rounded,
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.cell_tower_rounded,
              title: 'Select Network',
              subtitle: 'Auto-detect works when you type number',
              child: NetworkSelector(
                selected: _selectedNetwork,
                onChanged: _onNetworkChanged,
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.phone_android_rounded,
              title: 'Phone Number',
              subtitle: 'Who should receive the data?',
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                onChanged: _onPhoneChanged,
                decoration:
                    softFieldDecoration('Phone Number', Icons.phone_android),
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.data_usage_rounded,
              title: 'Choose a Plan',
              subtitle: 'Plans for ${kNetworks[_selectedNetwork].name}',
              child: _planGrid(),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Buy Data',
              icon: Icons.lock_rounded,
              onPressed: _canBuy ? _onContinue : null,
            ),
          ],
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

      // Taller cards to prevent vertical overflow
      childAspectRatio: 1.3,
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
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: selected ? kBlue : kSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? kBlue : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                plan.size,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : kText,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                plan.validity,
                style: TextStyle(
                  fontSize: 12,
                  color: selected
                      ? Colors.white70
                      : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 5),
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
}
