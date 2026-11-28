import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/screens/airtime_screen.dart';
import 'package:sign_in/screens/data_screen.dart';
import 'package:sign_in/screens/electricity_screen.dart';
import 'package:sign_in/screens/cable_tv_screen.dart';
import 'package:sign_in/screens/foreign_numbers_screen.dart';
import 'package:sign_in/screens/gift_cards_screen.dart';
import 'package:sign_in/screens/games_screen.dart';

class _Service {
  final String label;
  final IconData icon;
  final Color color;

  const _Service(this.label, this.icon, this.color);
}
class _Promo {
  final String image;

  const _Promo(this.image);
}
class _Txn {
  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;
  final String time;
  final IconData icon;
  final Color color;

  const _Txn(
    this.title,
    this.subtitle,
    this.amount,
    this.isCredit,
    this.time,
    this.icon,
    this.color,
  );
}


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
    bool _hideBalance = false;
  final double _balance = 125450.00;
    int _currentIndex = 0;

  final List<_Service> _services = const [
    _Service('Airtime', Icons.phone_android_rounded, Color(0xFF1E5BFF)),
    _Service('Data', Icons.language_rounded, Color(0xFF7B3FE4)),
    _Service('Electricity', Icons.bolt_rounded, Color(0xFFFF9F1C)),
    _Service('Cable TV', Icons.live_tv_rounded, Color(0xFF8E44F0)),
    _Service('Foreign\nNumbers', Icons.public_rounded, Color(0xFF1DB954)),
    _Service('Gift Cards', Icons.card_giftcard_rounded, Color(0xFFE53935)),
    _Service('Games', Icons.sports_esports_rounded, Color(0xFF2EAD4B)),
    _Service('More Services', Icons.apps_rounded, Color(0xFF1E5BFF)),
  ];
      final List<_Promo> _promos = const [
    _Promo('assets/images/kizzpay Bonus Rewards promo1.png'),
    _Promo('assets/images/kizzpay Gift Cards promo2.png'),
    _Promo('assets/images/kizzpay Foreign promo3.png'),
    
  ];
    final PageController _promoController = PageController();
  int _promoIndex = 0;
  Timer? _promoTimer;

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_promoController.hasClients) return;
      final next = (_promoIndex + 1) % _promos.length;
      _promoController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoController.dispose();
    super.dispose();
  }

    final List<_Txn> _txns = const [
    _Txn('Airtime Purchase', 'MTN 0803 123 4567', 1000, false,
        'Today, 9:15 AM', Icons.phone_android_rounded, Color(0xFF1E5BFF)),
    _Txn('Wallet Funding', 'Bank Transfer', 10000, true,
        'Yesterday, 7:30 PM', Icons.account_balance_wallet_rounded,
        Color(0xFF1DB954)),
    _Txn('Data Purchase', '1.5GB - MTN', 1500, false,
        'Yesterday, 6:20 PM', Icons.language_rounded, Color(0xFF7B3FE4)),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _dashboard(),
      _placeholder('Wallet'),
      _placeholder('Services'),
      _placeholder('History'),
      _profileTab(),
    ];

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _header(),
        const SizedBox(height: 18),
        _walletCard(),
        const SizedBox(height: 24),
        _sectionTitle('Quick Services', 'See All'),
        const SizedBox(height: 12),
        _servicesGrid(),
        const SizedBox(height: 22),
        _promoCarousel(),
        const SizedBox(height: 24),
        _sectionTitle('Recent Transactions', 'View All'),
        const SizedBox(height: 12),
        _transactions(),
      ],
    );
  }

  Widget _header() {
    return Row(
      children: [
        Image.asset(
          'assets/images/kizzpay_logo_transparent.png',
          height: 48,
          width: 48,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 12),
        Expanded(
         child:  Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                  children: [
                    TextSpan(text: 'Kizz', style: TextStyle(color: kText)),
                    TextSpan(text: 'Pay', style: TextStyle(color: kBlue)),
                  ],
                ),
              ),
              const Text(
                'Pay Smart. Live Better.',
                style: TextStyle(fontSize: 11, color: kText),
              ),
            ],
          ),
         ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none_rounded,
                size: 30,
                color: kBlue,
              ),
            ),
            Positioned(
              right: 6,
              top: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '2',
                  style: TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 4),
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: kBlue.withValues(alpha: 0.15),
              child: const Icon(Icons.person, color: kBlue, size: 28),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                height: 12,
                width: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
    String _money(double value) {
    final text = value.toStringAsFixed(2);
    final parts = text.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return '₦$whole.${parts[1]}';
  }

    Widget _walletCard() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: kBlue,
        boxShadow: [
          BoxShadow(
            color: kBlue.withValues(alpha: 0.30),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 1. wallet picture on the right
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 170,
            child: Image.asset(
              'assets/images/wallet_card.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),

          // 2. fade from the card color to transparent, so the picture blends in
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [kBlue, kBlue.withValues(alpha: 0)],
                  stops: const [0.45, 0.78],
                ),
              ),
            ),
          ),

          // 3. the content, on top
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning,',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                const Text(
                  'Paulson 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _hideBalance = !_hideBalance;
                        });
                      },
                      child: Icon(
                        _hideBalance
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _hideBalance ? '₦ ••••••' : _money(_balance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.account_balance_wallet_rounded,
                          size: 18,
                        ),
                        label: const Text('Fund Wallet'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: kBlue,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Withdraw'),
                        style: OutlinedButton.styleFrom(
  backgroundColor: kDarkBlue,
  foregroundColor: Colors.white,
  side: const BorderSide(color: Colors.white, width: 1.5),
  padding: const EdgeInsets.symmetric(vertical: 10),
  textStyle: const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
),     
                        
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
    Widget _sectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: kText,
          ),
        ),
        Row(
          children: [
            Text(
              action,
              style: const TextStyle(
                color: kBlue,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward_rounded, color: kBlue, size: 20),
          ],
        ),
      ],
    );
  }
    Widget _servicesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final service = _services[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
                            onTap: () {
            Widget? page;
                       if (service.label == 'Airtime') {
              page = const AirtimeScreen();
            } else if (service.label == 'Data') {
              page = const DataScreen();
                          } else if (service.label == 'Electricity') {
              page = const ElectricityScreen();
                       } else if (service.label == 'Cable TV') {
              page = const CableTvScreen();
                        } else if (service.label == 'Foreign\nNumbers') {
              page = const ForeignNumbersScreen();
                       } else if (service.label == 'Gift Cards') {
              page = const GiftCardsScreen();
            } else if (service.label == 'Games') {
              page = const GamesScreen();
            }
            if (page == null) return;
            final screen = page;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => screen),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(service.icon, size: 36, color: service.color),
                const SizedBox(height: 8),
                Text(
                  service.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
     Widget _promoCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _promoController,
            itemCount: _promos.length,
            onPageChanged: (index) {
              setState(() {
                _promoIndex = index;
              });
            },
            itemBuilder: (context, index) => _promoCard(_promos[index]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_promos.length, (i) {
            final active = i == _promoIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 8,
              width: active ? 22 : 8,
              decoration: BoxDecoration(
                color: active ? kBlue : kBlue.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _promoCard(_Promo promo) {
    return GestureDetector(
      onTap: () {},
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          promo.image,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: kBlue.withValues(alpha: 0.12),
              alignment: Alignment.center,
              child: const Icon(
                Icons.image_not_supported_outlined,
                color: kBlue,
                size: 40,
              ),
            );
          },
        ),
      ),
    );
  }
    Widget _transactions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          for (int i = 0; i < _txns.length; i++) ...[
            _txnRow(_txns[i]),
            if (i != _txns.length - 1)
              Divider(height: 1, color: Colors.grey.shade200),
          ],
        ],
      ),
    );
  }

  Widget _txnRow(_Txn t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: t.color,
            child: Icon(t.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${t.isCredit ? '+' : '-'} ${_money(t.amount)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: t.isCredit ? Colors.green.shade700 : kText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                t.time,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
    Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _navItem(0, Icons.home_rounded, 'Home'),
            _navItem(1, Icons.account_balance_wallet_outlined, 'Wallet'),
            _centerItem(),
            _navItem(3, Icons.history_rounded, 'History'),
            _navItem(4, Icons.person_outline_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _currentIndex == index;
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26, color: selected ? kBlue : kText),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? kBlue : kText,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              height: 3,
              width: 32,
              decoration: BoxDecoration(
                color: selected ? kBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centerItem() {
    final selected = _currentIndex == 2;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = 2;
        });
      },
      child: Transform.translate(
        offset: const Offset(0, -14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: kBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kBlue.withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Services',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? kBlue : kText,
              ),
            ),
          ],
        ),
      ),
    );
  }
    Widget _placeholder(String title) {
    return Center(
      child: Text(
        '$title - coming soon',
        style: const TextStyle(fontSize: 18, color: kText),
      ),
    );
  }

  Widget _profileTab() {
    final user = FirebaseAuth.instance.currentUser;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: kBlue,
            child: Icon(Icons.person, color: Colors.white, size: 44),
          ),
          const SizedBox(height: 12),
          Text(
            user?.email ?? '',
            style: const TextStyle(fontSize: 16, color: kText),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SigninScreen()),
              );
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}