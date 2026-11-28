import 'package:flutter/material.dart';
import 'package:sign_in/utils/app_colors.dart';

class AppNetwork {
  final String name;
  final Color color;
  final String logo;

  const AppNetwork(this.name, this.color, this.logo);
}

const List<AppNetwork> kNetworks = [
  AppNetwork('MTN', Color(0xFFFFC107), 'assets/images/mtn.png'),
  AppNetwork('Airtel', Color(0xFFE53935), 'assets/images/airtel.png'),
  AppNetwork('Glo', Color(0xFF2EAD4B), 'assets/images/glo.png'),
  AppNetwork('9mobile', Color(0xFF0B6B30), 'assets/images/9mobile.png'),
];

// Common Nigerian prefixes. Please double-check against the NCC list before launch.
const Map<String, List<String>> kPrefixes = {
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

// Returns the index of the network that matches the typed number, or null.
int? detectNetworkIndex(String phone) {
  if (phone.length < 4) return null;
  final prefix = phone.substring(0, 4);
  for (int i = 0; i < kNetworks.length; i++) {
    if (kPrefixes[kNetworks[i].name]!.contains(prefix)) return i;
  }
  return null;
}

class NetworkSelector extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const NetworkSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(kNetworks.length, (i) => _tile(i)),
    );
  }

  Widget _tile(int i) {
    final network = kNetworks[i];
    final isSelected = i == selected;
    final isLast = i == kNetworks.length - 1;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.only(right: isLast ? 0 : 10),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? kSoft : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? kBlue : kBlue.withValues(alpha: 0.12),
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
                        color: isSelected ? kBlue : kText,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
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
}