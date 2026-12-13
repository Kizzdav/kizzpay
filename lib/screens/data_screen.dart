import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/models/shared_catalog_models.dart';
import 'package:sign_in/reusable_widgets/network_selector.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/shared_catalog_service.dart';
import 'package:sign_in/utils/app_colors.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final SharedCatalogService _catalog = SharedCatalogService();

  late final Stream<List<AirtimeNetworkRecord>> _networksStream =
      _catalog.watchActiveAirtimeNetworks();

  String? _selectedNetworkId;
  String? _selectedPlanId;

  bool get _canBuy =>
      _phoneController.text.length == 11 && _selectedPlanId != null;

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

  void _onPhoneChanged(String value, List<AirtimeNetworkRecord> networks) {
    final matches = <({AirtimeNetworkRecord network, int length})>[];
    for (final network in networks) {
      for (final prefix in network.prefixes) {
        final normalized = prefix.replaceAll(RegExp(r'\D'), '');
        if (normalized.isNotEmpty && value.startsWith(normalized)) {
          matches.add((network: network, length: normalized.length));
        }
      }
    }

    matches.sort((a, b) => b.length.compareTo(a.length));
    final detected = matches.isEmpty ? null : matches.first.network;

    setState(() {
      if (detected != null && detected.id != _selectedNetworkId) {
        _selectedNetworkId = detected.id;
        _selectedPlanId = null;
      }
    });
  }

  void _onContinue(
    AirtimeNetworkRecord network,
    List<DataPlanRecord> plans,
  ) {
    final phone = _phoneController.text.trim();
    final validPhone = RegExp(r'^0[789][01]\d{8}$').hasMatch(phone);
    if (!validPhone) {
      _showMessage('Enter a valid 11-digit phone number');
      return;
    }

    DataPlanRecord? selectedPlan;
    for (final plan in plans) {
      if (plan.id == _selectedPlanId) {
        selectedPlan = plan;
        break;
      }
    }
    if (selectedPlan == null) {
      _showMessage('Please select a data plan');
      return;
    }

    showConfirmSheet(
      context,
      rows: {
        'Network': network.name,
        'Phone number': phone,
        'Data plan': selectedPlan.dataAmount,
        'Validity': selectedPlan.validity,
        'Price': '₦${selectedPlan.price}',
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
          builder: (context, networkSnapshot) {
            if (networkSnapshot.hasError) {
              return _stateMessage('Could not load networks. Check your connection and try again.');
            }
            if (networkSnapshot.connectionState == ConnectionState.waiting && !networkSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final networks = networkSnapshot.data ?? const <AirtimeNetworkRecord>[];
            if (networks.isEmpty) {
              return _stateMessage('No active mobile networks are configured yet.');
            }

            final selectedNetwork = networks.cast<AirtimeNetworkRecord?>().firstWhere(
              (network) => network?.id == _selectedNetworkId,
              orElse: () => networks.first,
            )!;

            return StreamBuilder<List<DataPlanRecord>>(
              stream: _catalog.watchActiveDataPlans(
                networkId: selectedNetwork.id,
                networkCode: selectedNetwork.code,
              ),
              builder: (context, planSnapshot) {
                if (planSnapshot.hasError) {
                  return _stateMessage('Could not load data plans. Please try again later.');
                }

                final plans = planSnapshot.data ?? const <DataPlanRecord>[];

                return ListView(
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
                      subtitle: 'Choose from plans managed by KizzPay.',
                      icon: Icons.wifi_rounded,
                    ),
                    const SizedBox(height: 18),
                    SectionCard(
                      icon: Icons.cell_tower_rounded,
                      title: 'Select Network',
                      subtitle: 'Only active providers are available.',
                      child: SharedNetworkSelector(
                        networks: networks,
                        selectedNetworkId: selectedNetwork.id,
                        onChanged: (network) {
                          setState(() {
                            _selectedNetworkId = network.id;
                            _selectedPlanId = null;
                          });
                        },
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
                        onChanged: (value) => _onPhoneChanged(value, networks),
                        decoration: softFieldDecoration('Phone Number', Icons.phone_android),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SectionCard(
                      icon: Icons.data_usage_rounded,
                      title: 'Choose a Plan',
                      subtitle: 'Plans for ${selectedNetwork.name}',
                      child: planSnapshot.connectionState == ConnectionState.waiting && !planSnapshot.hasData
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : plans.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    'No active data plans for ${selectedNetwork.name} yet.',
                                    style: TextStyle(color: cMuted),
                                  ),
                                )
                              : _planGrid(plans),
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: 'Buy Data',
                      icon: Icons.lock_rounded,
                      onPressed: _canBuy && plans.any((plan) => plan.id == _selectedPlanId)
                          ? () => _onContinue(selectedNetwork, plans)
                          : null,
                    ),
                  ],
                );
              },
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

  Widget _planGrid(List<DataPlanRecord> plans) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: plans.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemBuilder: (context, index) {
        final plan = plans[index];
        final selected = _selectedPlanId == plan.id;

        return GestureDetector(
          onTap: () => setState(() => _selectedPlanId = plan.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? kBlue : cSoft,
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
                  plan.dataAmount,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : cText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  plan.validity,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white70 : Colors.grey.shade600,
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
                if (plan.featured) ...[
                  const SizedBox(height: 3),
                  const Text(
                    'HOT DEAL',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
