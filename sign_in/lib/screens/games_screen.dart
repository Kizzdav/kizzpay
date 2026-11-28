import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/utils/app_colors.dart';

class _Pack {
  final int amount;
  final int price;

  const _Pack(this.amount, this.price);
}

class _Game {
  final String name;
  final String image;
  final Color color;
  final IconData icon;
  final String currency;
  final String idLabel;
  final bool needsZone;
  final List<_Pack> packs;

  const _Game({
    required this.name,
    required this.image,
    required this.color,
    required this.icon,
    required this.currency,
    required this.idLabel,
    required this.packs,
    this.needsZone = false,
  });
}

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  // Sample wallet. The real balance comes from your backend.
  static const int _wallet = 125450;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _zoneController = TextEditingController();

  int? _selectedGame;
  int? _selectedPack;
  String _query = '';

  // Sample games, packs and prices. Real ones come from your top-up provider.
  final List<_Game> _games = const [
    _Game(
      name: 'Call of Duty Mobile',
      image: 'assets/images/game_codm.png',
      color: Color(0xFF2B2B2B),
      icon: Icons.gps_fixed_rounded,
      currency: 'CP',
      idLabel: 'Player UID',
      packs: [
        _Pack(80, 1600),
        _Pack(400, 7800),
        _Pack(800, 15500),
        _Pack(2000, 38500),
      ],
    ),
    _Game(
      name: 'Free Fire',
      image: 'assets/images/game_freefire.png',
      color: Color(0xFFFF6B00),
      icon: Icons.local_fire_department_rounded,
      currency: 'Diamonds',
      idLabel: 'Player ID',
      packs: [
        _Pack(100, 1200),
        _Pack(310, 3600),
        _Pack(520, 6000),
        _Pack(1060, 12000),
      ],
    ),
    _Game(
      name: 'PUBG Mobile',
      image: 'assets/images/game_pubg.png',
      color: Color(0xFFE0A100),
      icon: Icons.shield_rounded,
      currency: 'UC',
      idLabel: 'Player ID',
      packs: [
        _Pack(60, 1500),
        _Pack(325, 7500),
        _Pack(660, 15000),
        _Pack(1800, 38000),
      ],
    ),
    _Game(
      name: 'Mobile Legends',
      image: 'assets/images/game_mlbb.png',
      color: Color(0xFF3A5BD9),
      icon: Icons.flash_on_rounded,
      currency: 'Diamonds',
      idLabel: 'User ID',
      needsZone: true,
      packs: [
        _Pack(86, 1700),
        _Pack(172, 3400),
        _Pack(344, 6800),
        _Pack(706, 13600),
      ],
    ),
    _Game(
      name: 'Genshin Impact',
      image: 'assets/images/game_genshin.png',
      color: Color(0xFF6C4BD1),
      icon: Icons.auto_awesome_rounded,
      currency: 'Crystals',
      idLabel: 'UID',
      packs: [
        _Pack(60, 1600),
        _Pack(330, 8000),
        _Pack(1090, 25000),
        _Pack(2240, 50000),
      ],
    ),
    _Game(
      name: 'EA FC Mobile',
      image: 'assets/images/game_eafc.png',
      color: Color(0xFF0B8F3A),
      icon: Icons.sports_soccer_rounded,
      currency: 'FC Points',
      idLabel: 'EA account email',
      packs: [
        _Pack(100, 1500),
        _Pack(500, 7500),
        _Pack(1070, 15000),
        _Pack(2200, 30000),
      ],
    ),
    _Game(
      name: 'Roblox',
      image: 'assets/images/game_roblox.png',
      color: Color(0xFFE53935),
      icon: Icons.extension_rounded,
      currency: 'Robux',
      idLabel: 'Roblox username',
      packs: [
        _Pack(400, 6500),
        _Pack(800, 13000),
        _Pack(1700, 26000),
        _Pack(4500, 65000),
      ],
    ),
    _Game(
      name: 'Clash of Clans',
      image: 'assets/images/game_coc.png',
      color: Color(0xFF1E88E5),
      icon: Icons.castle_rounded,
      currency: 'Gems',
      idLabel: 'Player tag',
      packs: [
        _Pack(500, 3800),
        _Pack(1200, 8800),
        _Pack(2500, 17500),
        _Pack(6500, 42000),
      ],
    ),
  ];

  _Game? get _game {
    final index = _selectedGame;
    if (index == null) return null;
    return _games[index];
  }

  _Pack? get _pack {
    final game = _game;
    final packIndex = _selectedPack;
    if (game == null || packIndex == null) return null;
    return game.packs[packIndex];
  }

  int? get _price => _pack?.price;

  // The real positions (in _games) of the games that match the search text.
  List<int> get _visible {
    final q = _query.trim().toLowerCase();
    final result = <int>[];
    for (int i = 0; i < _games.length; i++) {
      if (q.isEmpty || _games[i].name.toLowerCase().contains(q)) {
        result.add(i);
      }
    }
    return result;
  }

  bool get _canBuy {
    final game = _game;
    final price = _price;
    if (game == null || price == null) return false;
    if (_idController.text.trim().length < 5) return false;
    if (game.needsZone && _zoneController.text.trim().length < 4) return false;
    return price <= _wallet;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _idController.dispose();
    _zoneController.dispose();
    super.dispose();
  }

  String _commas(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (m) => ',',
        );
  }

  String _naira(int value) => '₦${_commas(value)}';

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _onGameSelected(int index) {
    setState(() {
      _selectedGame = index;
      _selectedPack = null;
    });
  }

  void _onBuy() {
    final game = _game;
    final pack = _pack;
    if (game == null || pack == null) return;

    showConfirmSheet(
      context,
      title: 'Confirm top-up',
      rows: {
        'Game': game.name,
        game.idLabel: _idController.text.trim(),
        if (game.needsZone) 'Zone ID': _zoneController.text.trim(),
        'Pack': '${_commas(pack.amount)} ${game.currency}',
        'Amount': _naira(pack.price),
      },
      onConfirm: () => _showMessage('Demo only: no money was charged yet'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    final pack = _pack;
    final price = _price;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const ServiceHeader(
              title: 'Games',
              subtitle: 'Top up your favorite games',
              icon: Icons.sports_esports_rounded,
            ),
            const SizedBox(height: 18),
            const ServiceHero(
              tag: 'GAME TOP-UP',
              title: 'Game Top-Up Store',
              subtitle: 'Get CP, Diamonds, UC and more in minutes.',
              icon: Icons.sports_esports_rounded,
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.videogame_asset_rounded,
              title: 'Select Game',
              subtitle: 'Search and choose a game',
              child: Column(
                children: [
                  _searchBar(),
                  const SizedBox(height: 14),
                  _gameGrid(),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.badge_outlined,
              title: 'Player Details',
              subtitle: game == null
                  ? 'Select a game first'
                  : 'Enter your ${game.name} account details',
              child: _playerSection(game),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.diamond_rounded,
              title: 'Select Pack',
              subtitle: game == null ? 'Packs appear here' : game.currency,
              child: _packSection(game),
            ),
            const SizedBox(height: 18),
            SectionCard(
              icon: Icons.receipt_long_rounded,
              title: 'Order Summary',
              subtitle: 'Check before you pay',
              child: _summaryBox({
                'Game': game == null ? '--' : game.name,
                'Pack': (game == null || pack == null)
                    ? '--'
                    : '${_commas(pack.amount)} ${game.currency}',
                'Total to pay': price == null ? '--' : _naira(price),
                'Wallet': _naira(_wallet),
              }),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Top Up Now',
              icon: Icons.lock_rounded,
              onPressed: _canBuy ? _onBuy : null,
            ),
            if (price != null && price > _wallet) ...[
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

  Widget _searchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _query = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search game',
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

  Widget _gameGrid() {
    final visible = _visible;
    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No game found',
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
      itemBuilder: (context, i) => _gameTile(visible[i]),
    );
  }

  Widget _gameTile(int index) {
    final game = _games[index];
    final selected = _selectedGame == index;

    return GestureDetector(
      onTap: () => _onGameSelected(index),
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
                        game.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _gameFallback(game);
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
            game.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

  Widget _gameFallback(_Game game) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [game.color, Color.lerp(game.color, Colors.black, 0.4)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(game.icon, color: Colors.white, size: 36),
          const SizedBox(height: 6),
          Text(
            game.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerSection(_Game? game) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _idController,
          onChanged: (_) {
            setState(() {});
          },
          decoration: softFieldDecoration(
            game == null ? 'Player ID' : game.idLabel,
            Icons.badge_outlined,
          ),
        ),
        if (game != null && game.needsZone) ...[
          const SizedBox(height: 14),
          TextField(
            controller: _zoneController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            onChanged: (_) {
              setState(() {});
            },
            decoration: softFieldDecoration('Zone ID', Icons.public_rounded),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          'Double-check your ID. A top-up sent to the wrong account cannot be reversed.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _packSection(_Game? game) {
    if (game == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'Select a game to see its packs',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: game.packs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 112,
      ),
      itemBuilder: (context, index) => _packCard(game, index),
    );
  }

  Widget _packCard(_Game game, int index) {
    final pack = game.packs[index];
    final selected = _selectedPack == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPack = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? kBlue : kSoft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.diamond_rounded,
                  size: 18,
                  color: selected ? Colors.white : kBlue,
                ),
                const SizedBox(width: 6),
                Text(
                  _commas(pack.amount),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : kText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              game.currency,
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white70 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _naira(pack.price),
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