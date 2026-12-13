import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/models/shared_catalog_models.dart';
import 'package:sign_in/reusable_widgets/network_selector.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/shared_catalog_service.dart';
import 'package:sign_in/utils/app_colors.dart';

class AirtimeScreen extends StatefulWidget {
  const AirtimeScreen({super.key});

  @override
  State<AirtimeScreen> createState() => _AirtimeScreenState();
}

class _AirtimeScreenState extends State<AirtimeScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final SharedCatalogService _catalog = SharedCatalogService();

  late final Stream<List<AirtimeNetworkRecord>> _networksStream =
      _catalog.watchActiveAirtimeNetworks();

  String? _selectedNetworkId;
  final List<int> _quickAmounts = const [100, 200, 500, 1000];

  bool get _canBuy {
    final amount = int.tryParse(_amountController.text.trim());
    return _phoneController.text.length == 11 && amount != null && amount >= 50;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _detectNetwork(String phone, List<AirtimeNetworkRecord> networks) {
    if (phone.length < 4) return;
    final matches = <({AirtimeNetworkRecord network, int length})>[];

    for (final network in networks) {
      for (final prefix in network.prefixes) {
        final normalized = prefix.replaceAll(RegExp(r'\D'), '');
        if (normalized.isNotEmpty && phone.startsWith(normalized)) {
          matches.add((network: network, length: normalized.length));
        }
      }
    }

    if (matches.isEmpty) return;
    matches.sort((a, b) => b.length.compareTo(a.length));
    _selectedNetworkId = matches.first.network.id;
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _onContinue(AirtimeNetworkRecord network) {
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

    showConfirmSheet(
      context,
      rows: {
        'Network': network.name,
        'Phone number': phone,
        'Amount': '₦$amount',
      },
      onConfirm: () => _showMessage('Demo only: no money was charged yet'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cBg,
      body: SafeArea(
        child: StreamBuilder<List<AirtimeNetworkRecord>>(
          stream: _networksStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _stateMessage('Could not load networks. Check your connection and try again.');
            }
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final networks = snapshot.data ?? const <AirtimeNetworkRecord>[];
            if (networks.isEmpty) {
              return _stateMessage('No active airtime networks are available yet. Please check back later.');
            }

            final selectedNetwork = networks.cast<AirtimeNetworkRecord?>().firstWhere(
              (network) => network?.id == _selectedNetworkId,
              orElse: () => networks.first,
            )!;

            return ListView(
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
                  subtitle: 'Buy airtime instantly for all active networks.',
                  icon: Icons.phone_iphone_rounded,
                ),
                const SizedBox(height: 18),
                SectionCard(
                  icon: Icons.cell_tower_rounded,
                  title: 'Select Network',
                  subtitle: 'Auto-detect uses prefixes configured by KizzPay.',
                  child: SharedNetworkSelector(
                    networks: networks,
                    selectedNetworkId: selectedNetwork.id,
                    onChanged: (network) => setState(() => _selectedNetworkId = network.id),
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  icon: Icons.receipt_long_rounded,
                  title: 'Recharge Details',
                  subtitle: 'Enter recipient and amount',
                  child: _detailsForm(networks),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Buy Airtime',
                  icon: Icons.lock_rounded,
                  onPressed: _canBuy ? () => _onContinue(selectedNetwork) : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _stateMessage(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: cText)),
      ),
    );
  }

  Widget _detailsForm(List<AirtimeNetworkRecord> networks) {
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
            setState(() => _detectNetwork(value, networks));
          },
          decoration: softFieldDecoration('Phone Number', Icons.phone_android),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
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
                onTap: () => setState(() => _amountController.text = '$value'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: isLast ? 0 : 10),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: selected ? kBlue : cSoft,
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
