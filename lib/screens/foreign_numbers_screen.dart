import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';

class _Country {
  final String name;
  final String flag;
  final int otpPrice;
  final int rentPrice;
  final int stock;

  const _Country(this.name, this.flag, this.otpPrice, this.rentPrice, this.stock);
}

class _AppService {
  final String name;
  final IconData icon;
  final Color color;

  const _AppService(this.name, this.icon, this.color);
}

class _PickItem {
  final String label;
  final Widget leading;

  const _PickItem(this.label, this.leading);
}

class ForeignNumbersScreen extends StatefulWidget {
  const ForeignNumbersScreen({super.key});

  @override
  State<ForeignNumbersScreen> createState() => _ForeignNumbersScreenState();
}

class _ForeignNumbersScreenState extends State<ForeignNumbersScreen> {
  // Sample wallet balance. Later this comes from Firestore.
  static const int _wallet = 125450;

  int _tab = 0;
  bool _prime = true;
  int? _country;
  int? _service;
  int? _rentCountry;
  int _months = 1;

  // Sample countries and prices in naira. Real ones come from your provider.
  final List<_Country> _countries = const [
    _Country('United States', '🇺🇸', 1500, 25000, 480),
    _Country('Canada', '🇨🇦', 1500, 26000, 210),
    _Country('United Kingdom', '🇬🇧', 1800, 30000, 150),
    _Country('Germany', '🇩🇪', 2000, 32000, 90),
    _Country('Philippines', '🇵🇭', 1200, 18000, 300),
    _Country('Colombia', '🇨🇴', 1000, 16000, 120),
    _Country('Australia', '🇦🇺', 2200, 36000, 60),
    _Country('India', '🇮🇳', 900, 14000, 540),
  ];

  final List<_AppService> _services = const [
    _AppService('WhatsApp', Icons.chat_rounded, Color(0xFF25D366)),
    _AppService('Telegram', Icons.send_rounded, Color(0xFF2AABEE)),
    _AppService('Facebook', Icons.facebook_rounded, Color(0xFF1877F2)),
    _AppService('Instagram', Icons.camera_alt_rounded, Color(0xFFE1306C)),
    _AppService('TikTok', Icons.music_note_rounded, Color(0xFF111111)),
    _AppService('Google', Icons.mail_rounded, Color(0xFFEA4335)),
    _AppService('Signal', Icons.security_rounded, Color(0xFF3A76F0)),
  ];

  final List<int> _durations = const [1, 2, 3, 4, 6, 12];

  int? get _otPrice {
    final c = _country;
    if (c == null || _service == null) return null;
    final base = _countries[c].otpPrice;
    return _prime ? base : (base * 0.7).round();
  }

  int? get _rentTotal {
    final c = _rentCountry;
    if (c == null) return null;
    return _countries[c].rentPrice * _months;
  }

  int? get _payable => _tab == 0 ? _otPrice : _rentTotal;

  bool get _enough {
    final p = _payable;
    return p != null && p <= _wallet;
  }

  String _naira(int value) {
    final text = value.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (m) => ',',
        );
    return '₦$text';
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _onBuy() {
    final price = _payable;
    if (price == null) return;

    if (_tab == 0) {
      final c = _country;
      final s = _service;
      if (c == null || s == null) return;
      showConfirmSheet(
        context,
        rows: {
          'Type': 'One-time (${_prime ? 'Prime' : 'Alternate'})',
          'Country': _countries[c].name,
          'Service': _services[s].name,
          'Amount': _naira(price),
        },
        onConfirm: () => _showMessage('Demo only: no money was charged yet'),
      );
    } else {
      final c = _rentCountry;
      if (c == null) return;
      showConfirmSheet(
        context,
        rows: {
          'Type': 'Rental number',
          'Country': _countries[c].name,
          'Duration': '$_months ${_months == 1 ? 'month' : 'months'}',
          'Amount': _naira(price),
        },
        onConfirm: () => _showMessage('Demo only: no money was charged yet'),
      );
    }
  }

  void _showPicker({
    required String title,
    required List<_PickItem> items,
    required ValueChanged<int> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      return ListTile(
                        leading: items[i].leading,
                        title: Text(
                          items[i].label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: kText,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          onSelected(i);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pickCountry({required bool rental}) {
    _showPicker(
      title: 'Select country',
      items: _countries.map((c) => _PickItem(c.name, _flagBox(c.flag))).toList(),
      onSelected: (i) {
        setState(() {
          if (rental) {
            _rentCountry = i;
          } else {
            _country = i;
          }
        });
      },
    );
  }

  void _pickService() {
    _showPicker(
      title: 'Select service',
      items: _services.map((s) => _PickItem(s.name, _serviceBox(s))).toList(),
      onSelected: (i) {
        setState(() {
          _service = i;
        });
      },
    );
  }

  void _pickDuration() {
    _showPicker(
      title: 'Duration (months)',
      items: _durations
          .map((m) => _PickItem(
                '$m ${m == 1 ? 'month' : 'months'}',
                const Icon(Icons.calendar_month_rounded, color: kBlue),
              ))
          .toList(),
      onSelected: (i) {
        setState(() {
          _months = _durations[i];
        });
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
            _topBar(),
            const SizedBox(height: 18),
            const Text(
              'Foreign Numbers',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: kText,
              ),
            ),
            const SizedBox(height: 14),
            _tabSwitch(),
            const SizedBox(height: 14),
            // _tutorialStrip(),
            const SizedBox(height: 14),
            _tab == 0 ? _oneTimeCard() : _rentalCard(),
            const SizedBox(height: 22),
            PrimaryButton(
              label: _tab == 0 ? 'Buy Number' : 'Rent Number',
              icon: Icons.lock_rounded,
              onPressed: _enough ? _onBuy : null,
            ),
            if (_payable != null && !_enough) ...[
              const SizedBox(height: 12),
              const Text(
                'Insufficient wallet balance. Fund your wallet to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: cardShadow(),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: kText,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _showMessage('History coming soon'),
          child: const Text(
            'View History',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kBlue,
              decoration: TextDecoration.underline,
              decorationColor: kBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tabSwitch() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: kSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          _tabOption('One-Time Number', 0),
          _tabOption('Rentals', 1),
        ],
      ),
    );
  }

  Widget _tabOption(String text, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tab = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? kBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: kBlue.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  // Widget _tutorialStrip() {
  //   return GestureDetector(
  //     onTap: () => _showMessage('Tutorial video coming soon'),
  //     child: Row(
  //       children: [
  //         Container(
  //           padding: const EdgeInsets.all(4),
  //           decoration: BoxDecoration(
  //             color: Colors.red,
  //             borderRadius: BorderRadius.circular(6),
  //           ),
  //           child: const Icon(
  //             Icons.play_arrow_rounded,
  //             color: Colors.white,
  //             size: 16,
  //           ),
  //         ),
  //         const SizedBox(width: 20),
          // Expanded(
          //   child: Text(
          //     _tab == 0
          //         ? 'Watch tutorials on how to buy One-Time numbers'
          //         : 'Watch tutorials on how to rent numbers',
          //     style: const TextStyle(fontSize: 13, color: kText),
          //   ),
  //         // ),
  //       ],
  //     ),
  //   );
  // }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: cardShadow(),
      ),
      child: child,
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
    );
  }

  Widget _oneTimeCard() {
    final c = _country;
    final s = _service;
    final price = _otPrice;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Place Order',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _radioOption('Prime', true),
              const SizedBox(width: 10),
              _radioOption('Alternate', false),
            ],
          ),
          _label('Country'),
          _dropField(
            hint: 'Select Country',
            value: c == null ? null : _countries[c].name,
            leading: c == null ? null : _flagBox(_countries[c].flag),
            onTap: () => _pickCountry(rental: false),
          ),
          _label('Service'),
          _dropField(
            hint: 'Select Service',
            value: s == null ? null : _services[s].name,
            leading: s == null ? null : _serviceBox(_services[s]),
            onTap: _pickService,
          ),
          const SizedBox(height: 16),
          _summaryBox({
            'Price': price == null ? '--' : _naira(price),
            'Available Stock': c == null ? '--' : '${_countries[c].stock}',
            'Wallet': _naira(_wallet),
          }),
        ],
      ),
    );
  }

  Widget _rentalCard() {
    final c = _rentCountry;
    final total = _rentTotal;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Place Rental Order',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          _label('Country'),
          _dropField(
            hint: 'Select Country',
            value: c == null ? null : _countries[c].name,
            leading: c == null ? null : _flagBox(_countries[c].flag),
            onTap: () => _pickCountry(rental: true),
          ),
          _label('Duration (months)'),
          _dropField(
            hint: 'Select duration',
            value: '$_months ${_months == 1 ? 'month' : 'months'}',
            onTap: _pickDuration,
          ),
          const SizedBox(height: 16),
          _summaryBox({
            'Unit Price': c == null ? '--' : '${_naira(_countries[c].rentPrice)}/mo',
            'Payable Amount': total == null ? '--' : _naira(total),
            'Available Stock': c == null ? '--' : '${_countries[c].stock}',
            'Wallet': _naira(_wallet),
          }),
        ],
      ),
    );
  }

  Widget _radioOption(String label, bool prime) {
    final selected = _prime == prime;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _prime = prime;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? kSoft : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? kBlue : kBlue.withValues(alpha: 0.15),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: selected ? kBlue : kBlue.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? kBlue : kText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropField({
    required String hint,
    String? value,
    Widget? leading,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kBlue.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                value ?? hint,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: value == null ? FontWeight.w400 : FontWeight.w700,
                  color: value == null ? Colors.grey.shade500 : kText,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: kText),
          ],
        ),
      ),
    );
  }

  Widget _flagBox(String flag) {
    return Container(
      height: 40,
      width: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: kSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(flag, style: const TextStyle(fontSize: 22)),
    );
  }

  Widget _serviceBox(_AppService service) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: service.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(service.icon, color: Colors.white, size: 22),
    );
  }

  Widget _summaryBox(Map<String, String> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: rows.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(e.key, style: const TextStyle(color: kText)),
                Text(
                  e.value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}