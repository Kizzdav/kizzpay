import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/screens/kyc_screen.dart';
import 'package:sign_in/services/kyc_service.dart';

class _GiftCard {
  final String name;
  final String image;
  final Color color;
  final IconData icon;

  const _GiftCard(this.name, this.image, this.color, this.icon);
}

class _Region {
  final String name;
  final String flag;
  final String code;
  final String symbol;
  final int buyRate;
  final int sellRate;

  const _Region(
    this.name,
    this.flag,
    this.code,
    this.symbol,
    this.buyRate,
    this.sellRate,
  );
}

class GiftCardsScreen extends StatefulWidget {
  const GiftCardsScreen({super.key});

  @override
  State<GiftCardsScreen> createState() => _GiftCardsScreenState();
}

class _GiftCardsScreenState extends State<GiftCardsScreen> {
  // Sample values. Real rates and the wallet balance come from your backend.
  static const int _wallet = 125450;
  static const int _minAmount = 10;
  static const int _maxAmount = 500;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  int _tab = 0; // 0 = buy, 1 = sell
  int _region = 0;
  int? _selectedCard;
  bool _eCode = true;
  String _query = '';

  final List<_Region> _regions = const [
    _Region('United States', '🇺🇸', 'USD', '\$', 1600, 1450),
    _Region('United Kingdom', '🇬🇧', 'GBP', '£', 2050, 1850),
    _Region('Canada', '🇨🇦', 'CAD', 'C\$', 1150, 1000),
    _Region('Europe', '🇪🇺', 'EUR', '€', 1750, 1580),
    _Region('Australia', '🇦🇺', 'AUD', 'A\$', 1050, 930),
  ];

  final List<_GiftCard> _cards = const [
    _GiftCard('Amazon', 'assets/images/gc_amazon.png', Color(0xFFFF9900),
        Icons.shopping_cart_rounded),
    _GiftCard('iTunes', 'assets/images/gc_itunes.png', Color(0xFFE1306C),
        Icons.music_note_rounded),
    _GiftCard('Steam', 'assets/images/gc_steam.png', Color(0xFF1B2838),
        Icons.sports_esports_rounded),
    _GiftCard('Google Play', 'assets/images/gc_google_play.png',
        Color(0xFF34A853), Icons.play_arrow_rounded),
    _GiftCard('Netflix', 'assets/images/gc_netflix.png', Color(0xFFE50914),
        Icons.movie_rounded),
    _GiftCard('Xbox', 'assets/images/gc_xbox.png', Color(0xFF107C10),
        Icons.videogame_asset_rounded),
    _GiftCard('PlayStation', 'assets/images/gc_playstation.png',
        Color(0xFF003791), Icons.gamepad_rounded),
    _GiftCard('Spotify', 'assets/images/gc_spotify.png', Color(0xFF1DB954),
        Icons.headphones_rounded),
    _GiftCard('Walmart', 'assets/images/gc_walmart.png', Color(0xFF0071CE),
        Icons.storefront_rounded),
    _GiftCard('Razer Gold', 'assets/images/gc_razer.png', Color(0xFF00B050),
        Icons.bolt_rounded),
  ];

  bool get _isBuy => _tab == 0;

  // The real positions (in _cards) of the cards that match the search text.
  List<int> get _visible {
    final q = _query.trim().toLowerCase();
    final result = <int>[];
    for (int i = 0; i < _cards.length; i++) {
      if (q.isEmpty || _cards[i].name.toLowerCase().contains(q)) {
        result.add(i);
      }
    }
    return result;
  }

  int? get _amount {
    final value = int.tryParse(_amountController.text.trim());
    if (value == null || value < _minAmount || value > _maxAmount) return null;
    return value;
  }

  int get _rate {
    final region = _regions[_region];
    return _isBuy ? region.buyRate : region.sellRate;
  }

  int? get _total {
    final amount = _amount;
    if (amount == null) return null;
    return amount * _rate;
  }

  bool get _validEmail => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
      .hasMatch(_emailController.text.trim());

  bool get _canSubmit {
    final total = _total;
    if (_selectedCard == null || total == null) return false;
    if (_isBuy) return _validEmail && total <= _wallet;
    return true;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    _emailController.dispose();
    super.dispose();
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

  void _pickRegion() {
    showOptionSheet(
      context,
      title: 'Select country',
      options: _regions.map((r) => '${r.flag}  ${r.name} (${r.code})').toList(),
      selected: _region,
      icon: Icons.public_rounded,
      onSelected: (i) {
        setState(() {
          _region = i;
        });
      },
    );
  }

  void _onSubmit() {
    final cardIndex = _selectedCard;
    final amount = _amount;
    final total = _total;
    if (cardIndex == null || amount == null || total == null) return;

    final region = _regions[_region];
    final value = '${region.symbol}$amount';

    if (_isBuy) {
      showConfirmSheet(
        context,
        rows: {
          'Gift card': _cards[cardIndex].name,
          'Country': region.name,
          'Value': value,
          'Email': _emailController.text.trim(),
          'Amount': _naira(total),
        },
        onConfirm: () => _showMessage('Demo only: no money was charged yet'),
      );
    } else {
      showConfirmSheet(
        context,
        title: 'Confirm sell request',
        rows: {
          'Gift card': _cards[cardIndex].name,
          'Country': region.name,
          'Card type': _eCode ? 'E-code' : 'Physical',
          'Value': value,
          'You receive': _naira(total),
        },
        onConfirm: () => _showMessage('Demo only: no request was sent yet'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final region = _regions[_region];
    final cardIndex = _selectedCard;
    final amount = _amount;
    final total = _total;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const ServiceHeader(
              title: 'Gift Cards',
              subtitle: 'Buy and sell gift cards',
              icon: Icons.card_giftcard_rounded,
            ),
            const SizedBox(height: 18),
            _tabSwitch(),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.public_rounded,
              title: 'Country',
              subtitle: 'Choose the card region and currency',
              child: SelectRow(
                icon: Icons.public_rounded,
                title: '${region.flag}  ${region.name}',
                subtitle: 'Currency: ${region.code}',
                onTap: _pickRegion,
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.style_rounded,
              title: 'Select Gift Card',
              subtitle: 'Search and choose a brand',
              child: Column(
                children: [
                  _searchBar(),
                  const SizedBox(height: 14),
                  _cardGrid(),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.payments_outlined,
              title: 'Amount',
              subtitle:
                  'Card value in ${region.code} (${region.symbol}$_minAmount to ${region.symbol}$_maxAmount)',
              child: _amountSection(region),
            ),
            if (_isBuy) ...[
              const SizedBox(height: 18),
              SectionCard(
                icon: Icons.mark_email_read_rounded,
                title: 'Delivery',
                subtitle: 'Where should we send the code?',
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    setState(() {});
                  },
                  decoration: softFieldDecoration(
                    'Email address',
                    Icons.email_outlined,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.receipt_long_rounded,
              title: 'Order Summary',
              subtitle: 'Check before you continue',
              child: _summaryBox({
                'Gift card': cardIndex == null ? '--' : _cards[cardIndex].name,
                'Country': region.name,
                if (!_isBuy) 'Card type': _eCode ? 'E-code' : 'Physical',
                'Value': amount == null ? '--' : '${region.symbol}$amount',
                'Rate': '${_naira(_rate)} / ${region.symbol}1',
                _isBuy ? 'Total to pay' : 'You receive':
                    total == null ? '--' : _naira(total),
                if (_isBuy) 'Wallet': _naira(_wallet),
              }),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: _isBuy ? 'Buy Gift Card' : 'Submit Sell Request',
              icon: Icons.lock_rounded,
              onPressed: _canSubmit ? _onSubmit : null,
            ),
            if (_isBuy && total != null && total > _wallet) ...[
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

  Widget _tabSwitch() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: kSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          _tabOption('Buy Cards', 0),
          _tabOption('Sell Cards', 1),
        ],
      ),
    );
  }

  Widget _tabOption(String text, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
                onTap: () {
          if (index == 1 && KycService.tier.value < 3) {
            showKycRequired(context, 3, 'Selling gift cards');
            return;
          }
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

  Widget _searchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _query = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search gift card',
        hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: const Icon(Icons.search_rounded, color: kBlue),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, color: kText),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _query = '';
                  });
                },
              ),
        filled: true,
        fillColor: kSoft,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _cardGrid() {
    final visible = _visible;
    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No gift card found',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visible.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 132,
      ),
      itemBuilder: (context, i) => _cardTile(visible[i]),
    );
  }

  Widget _cardTile(int index) {
    final card = _cards[index];
    final selected = _selectedCard == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCard = index;
        });
      },
      child: Column(
        children: [
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? kBlue : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        card.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _cardFallback(card);
                        },
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        height: 22,
                        width: 22,
                        decoration: const BoxDecoration(
                          color: kBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            card.name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? kBlue : kText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardFallback(_GiftCard card) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [card.color, Color.lerp(card.color, Colors.black, 0.35)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(card.icon, color: Colors.white, size: 34),
          const SizedBox(height: 6),
          Text(
            card.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountSection(_Region region) {
    return Column(
      children: [
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          onChanged: (_) {
            setState(() {});
          },
          decoration: softFieldDecoration(
            'Amount in ${region.code}',
            Icons.attach_money_rounded,
          ),
        ),
        if (!_isBuy) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              _typePill('E-code', true),
              const SizedBox(width: 12),
              _typePill('Physical card', false),
            ],
          ),
        ],
      ],
    );
  }

  Widget _typePill(String text, bool eCode) {
    final selected = _eCode == eCode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _eCode = eCode;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? kBlue : kSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : kBlue,
            ),
          ),
        ),
      ),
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