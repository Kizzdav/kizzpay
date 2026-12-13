import 'package:flutter/material.dart';
import 'package:sign_in/models/shared_catalog_models.dart';
import 'package:sign_in/utils/app_colors.dart';

class AppNetwork {
  final String name;
  final Color color;
  final String logo;

  const AppNetwork(this.name, this.color, this.logo);
}

// Legacy static options remain for any older screen that still uses them.
// New Airtime/Data purchase forms use SharedNetworkSelector below.
const List<AppNetwork> kNetworks = [
  AppNetwork('MTN', Color(0xFFFFC107), 'assets/images/mtn.png'),
  AppNetwork('Airtel', Color(0xFFE53935), 'assets/images/airtel.png'),
  AppNetwork('Glo', Color(0xFF2EAD4B), 'assets/images/glo.png'),
  AppNetwork('9mobile', Color(0xFF0B6B30), 'assets/images/9mobile.png'),
];

const Map<String, List<String>> kPrefixes = {
  'MTN': ['0703', '0704', '0706', '0803', '0806', '0810', '0813', '0814', '0816', '0903', '0906', '0913', '0916'],
  'Airtel': ['0701', '0708', '0802', '0808', '0812', '0901', '0902', '0904', '0907', '0912'],
  'Glo': ['0705', '0805', '0807', '0811', '0815', '0905', '0915'],
  '9mobile': ['0809', '0817', '0818', '0908', '0909'],
};

int? detectNetworkIndex(String phone) {
  if (phone.length < 4) return null;
  final prefix = phone.substring(0, 4);
  for (int i = 0; i < kNetworks.length; i++) {
    if (kPrefixes[kNetworks[i].name]!.contains(prefix)) return i;
  }
  return null;
}

/// Displays networks configured by the web admin panel.
/// Prefixes and logo URLs come from Firestore, not a mobile hardcoded list.
class SharedNetworkSelector extends StatelessWidget {
  final List<AirtimeNetworkRecord> networks;
  final String selectedNetworkId;
  final ValueChanged<AirtimeNetworkRecord> onChanged;

  const SharedNetworkSelector({
    super.key,
    required this.networks,
    required this.selectedNetworkId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: networks.map((network) {
          final selected = network.id == selectedNetworkId;
          return GestureDetector(
            onTap: () => onChanged(network),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 78,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected ? cSoft : cCard,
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
                          child: _networkLogo(network),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          network.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: selected ? kBlue : cText,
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
          );
        }).toList(),
      ),
    );
  }

  Widget _networkLogo(AirtimeNetworkRecord network) {
    final fallback = _fallbackLogo(network.code, network.name);
    final url = network.logoUrl.trim();

    if (url.startsWith('https://') || url.startsWith('http://')) {
      return Image.network(
        url,
        height: 44,
        width: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackAvatar(network, fallback),
      );
    }

    final asset = url.isNotEmpty ? url : fallback;
    return Image.asset(
      asset,
      height: 44,
      width: 44,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallbackAvatar(network, fallback),
    );
  }

  Widget _fallbackAvatar(AirtimeNetworkRecord network, String fallback) {
    final color = switch (network.code.toUpperCase()) {
      'MTN' => const Color(0xFFFFC107),
      'AIRTEL' => const Color(0xFFE53935),
      'GLO' => const Color(0xFF2EAD4B),
      '9MOBILE' => const Color(0xFF0B6B30),
      _ => kBlue,
    };
    return CircleAvatar(
      radius: 22,
      backgroundColor: color,
      child: Text(
        network.name.isEmpty ? '?' : network.name[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _fallbackLogo(String code, String name) {
    switch (code.toUpperCase().trim()) {
      case 'MTN':
        return 'assets/images/mtn.png';
      case 'AIRTEL':
        return 'assets/images/airtel.png';
      case 'GLO':
        return 'assets/images/glo.png';
      case '9MOBILE':
        return 'assets/images/9mobile.png';
      default:
        return 'assets/images/mtn.png';
    }
  }
}
