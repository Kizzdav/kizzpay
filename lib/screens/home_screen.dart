import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:sign_in/models/shared_catalog_models.dart';
import 'package:sign_in/services/shared_catalog_service.dart';

import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/reusable_widgets/txn_widgets.dart';
import 'package:sign_in/screens/history_screen.dart';
import 'package:sign_in/screens/profile_screen.dart';
import 'package:sign_in/screens/settings_screen.dart';
import 'package:sign_in/screens/services_tab.dart';
import 'package:sign_in/services/transaction_service.dart';
import 'package:sign_in/services/user_service.dart';
import 'package:sign_in/services/kyc_service.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/utils/format.dart';
import 'package:sign_in/utils/service_catalog.dart';
import 'package:sign_in/utils/theme_controller.dart';
import 'package:sign_in/services/wallet_service.dart';

class _Promo {
  final String image;

  const _Promo(this.image);
}

class HomeScreen extends StatefulWidget {
  final int initialTab;

  const HomeScreen({super.key, this.initialTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hideBalance = false;
  int _currentIndex = 0;

  StreamSubscription<UserProfile?>? _profileSub;
  UserProfile? _profile;

  StreamSubscription<WalletAccount>? _walletSub;
  WalletAccount? _wallet;

  final SharedCatalogService _catalog = SharedCatalogService();
  late final Stream<List<CatalogServiceRecord>> _servicesStream =
      _catalog.watchServices();
  StreamSubscription<List<PromotionRecord>>? _promoSub;
  List<PromotionRecord> _adminPromos = [];
  bool _hasDashboardPromoConfig = false;

  int get _promoCount => _hasDashboardPromoConfig
      ? _adminPromos.length
      : _promos.length;

  Stream<List<TxnItem>> _recentStream =
      Stream<List<TxnItem>>.value(const []);

  final PageController _promoController = PageController();

  int _promoIndex = 0;
  Timer? _promoTimer;

  final List<_Promo> _promos = const [
    _Promo('assets/images/kizzpay Bonus Rewards promo1.png'),
    _Promo('assets/images/kizzpay Gift Cards promo2.png'),
    _Promo('assets/images/kizzpay Foreign promo3.png'),
  ];

  Color get _muted => isDarkMode ? Colors.white60 : Colors.grey.shade600;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialTab;

    // Refresh KYC without resetting the user's existing tier.
    KycService.refresh();

    _loadPromotions();
    _startPromoTimer();
    _loadUserData();
  }

  // ---------------------------------------------------------
  // USER DATA
  // ---------------------------------------------------------

  void _loadUserData() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    UserService.ensureProfile(user).catchError((error) {
      debugPrint('Profile initialization failed: $error');
    });

    _profileSub = UserService.watch(user.uid).listen(
      (profile) {
        if (!mounted) return;

        setState(() {
          _profile = profile;
        });
      },
      onError: (error) {
        debugPrint('Profile stream error: $error');
      },
    );

    _recentStream = TransactionService.watch(
      user.uid,
      limit: 3,
    );

    _walletSub = WalletService.watchWallet(
      uid: user.uid,
      currency: 'NGN',
    ).listen(
      (wallet) {
        if (!mounted) return;

        setState(() {
          _wallet = wallet;
        });
      },
      onError: (error) {
        debugPrint('Wallet stream error: $error');
      },
    );
  }

  // ---------------------------------------------------------
  // PROMO CAROUSEL
  // ---------------------------------------------------------

  void _loadPromotions() {
    _promoSub = _catalog.watchPromotions(page: 'dashboard').listen(
      (promotions) {
        if (!mounted) return;
        setState(() {
          _hasDashboardPromoConfig = promotions.isNotEmpty;
          _adminPromos = promotions.where((promotion) => promotion.active).toList();
          if (_promoIndex >= _promoCount) _promoIndex = 0;
        });
        if (_promoController.hasClients && _promoIndex == 0) {
          _promoController.jumpToPage(0);
        }
      },
      onError: (error) {
        debugPrint('Dashboard promotions stream error: $error');
      },
    );
  }

  void _startPromoTimer() {
    _promoTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) {
        if (!mounted || !_promoController.hasClients || _promoCount < 2) return;

        final next = (_promoIndex + 1) % _promoCount;

        _promoController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  void _onPromoChanged(int index) {
    if (!mounted) return;

    setState(() {
      _promoIndex = index;
    });
  }

  // ---------------------------------------------------------
  // DISPOSE
  // ---------------------------------------------------------

  @override
  void dispose() {
    _promoTimer?.cancel();
    _profileSub?.cancel();
    _walletSub?.cancel();
    _promoSub?.cancel();
    _promoController.dispose();

    super.dispose();
  }

  // ---------------------------------------------------------
  // USER DETAILS
  // ---------------------------------------------------------

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';

    return 'Good evening,';
  }

  String get _displayName {
    final name = _profile?.name.trim() ?? '';

    if (name.isNotEmpty) return name;

    final user = FirebaseAuth.instance.currentUser;

    return user?.email?.split('@').first ?? 'there';
  }

  String get _balanceText {
    final wallet = _wallet;

    if (wallet == null) return '₦ --';

    return nairaFromKobo(wallet.availableKobo);
  }

  // ---------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _dashboard(),
      _placeholder('Wallet'),
      const ServicesTab(),
      const HistoryTab(),
      const SettingsTab(),
    ];

    return Scaffold(
      backgroundColor: cBg,
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  // ---------------------------------------------------------
  // DASHBOARD
  // ---------------------------------------------------------

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _header(),
        const SizedBox(height: 18),

        _walletCard(),
        const SizedBox(height: 24),

        _sectionTitle('Quick Services'),
        const SizedBox(height: 12),

        _servicesGrid(),
        const SizedBox(height: 22),

        _promoCarousel(),
        const SizedBox(height: 24),

        _sectionTitle(
          'Recent Transactions',
          'View All',
          () => _changeTab(3),
        ),
        const SizedBox(height: 12),

        _transactions(),
      ],
    );
  }

  // ---------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                  children: [
                    TextSpan(
                      text: 'Kizz',
                      style: TextStyle(color: cText),
                    ),
                    const TextSpan(
                      text: 'Pay',
                      style: TextStyle(color: kBlue),
                    ),
                  ],
                ),
              ),
              Text(
                'Pay Smart. Live Better.',
                style: TextStyle(
                  fontSize: 11,
                  color: cText,
                ),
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
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(width: 4),

        GestureDetector(
          onTap: _openProfile,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: kBlue.withValues(alpha: 0.15),
                child: Text(
                  _displayName.isNotEmpty
                      ? _displayName[0].toUpperCase()
                      : 'K',
                  style: const TextStyle(
                    color: kBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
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
                    border: Border.all(
                      color: cBg,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // WALLET CARD (blue card with white text: same in both themes)
  // ---------------------------------------------------------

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
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 170,
            child: Image.asset(
              'assets/images/wallet_card.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
          ),

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    kBlue,
                    kBlue.withValues(alpha: 0),
                  ],
                  stops: const [0.45, 0.78],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),

                Text(
                  _displayName,
                  style: const TextStyle(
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

                    Flexible(
                      child: Text(
                        _hideBalance ? '₦ ••••••' : _balanceText,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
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
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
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
                        icon: const Icon(
                          Icons.send_rounded,
                          size: 18,
                        ),
                        label: const Text('Withdraw'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: kDarkBlue,
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Colors.white,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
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

  // ---------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------

  Widget _sectionTitle(
    String title, [
    String? action,
    VoidCallback? onAction,
  ]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: cText,
          ),
        ),

        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Row(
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
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: kBlue,
                  size: 20,
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------
  // QUICK SERVICES
  // ---------------------------------------------------------

  Widget _servicesGrid() {
    return StreamBuilder<List<CatalogServiceRecord>>(
      stream: _servicesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError ||
            (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) ||
            (snapshot.hasData && snapshot.data!.isEmpty)) {
          return _quickServicesGrid(kServices.where((item) => item.quick).toList());
        }

        final records = snapshot.data ?? const <CatalogServiceRecord>[];
        final quick = <ServiceItem>[];

        for (final record in records) {
          if (record.status != 'active' && record.status != 'coming_soon') {
            continue;
          }
          final route = _routeForCatalogService(record.name);
          if (route == null || !route.quick) continue;

          final canOpen = record.status == 'active' && route.page != null;
          quick.add(ServiceItem(
            record.name,
            route.icon,
            route.group,
            page: canOpen ? route.page : null,
            quick: true,
            minTier: route.minTier,
          ));
        }

        return _quickServicesGrid(quick);
      },
    );
  }

  Widget _quickServicesGrid(List<ServiceItem> quick) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: quick.length + 1,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 96,
      ),
      itemBuilder: (context, index) {
        if (index == quick.length) {
          return ServiceTile(
            label: 'More Services',
            icon: Icons.apps_rounded,
            onTap: () => _changeTab(2),
          );
        }

        final item = quick[index];
        return ServiceTile(
          label: item.name,
          icon: item.icon,
          soon: item.soon,
          onTap: () => openService(context, item),
        );
      },
    );
  }

  ServiceItem? _routeForCatalogService(String name) {
    final key = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final aliases = <String, String>{
      'mobiledata': 'data',
      'gaming': 'games',
      'sportsbetting': 'betting',
      'tvsubscription': 'cabletv',
      'cabletelevision': 'cabletv',
    };
    final wanted = aliases[key] ?? key;

    for (final item in kServices) {
      final itemKey = item.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (itemKey == wanted) return item;
    }
    return null;
  }

  // ---------------------------------------------------------
  // PROMO CAROUSEL
  // ---------------------------------------------------------

  Widget _promoCarousel() {
    if (_promoCount == 0) return const SizedBox.shrink();
    final hasAdminPromos = _hasDashboardPromoConfig;

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _promoController,
            itemCount: _promoCount,
            onPageChanged: _onPromoChanged,
            itemBuilder: (context, index) {
              return hasAdminPromos
                  ? _adminPromoCard(_adminPromos[index])
                  : _promoCard(_promos[index]);
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_promoCount, (index) {
            final active = index == _promoIndex;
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

  Widget _adminPromoCard(PromotionRecord promo) {
    final hasImage = promo.imageUrl.startsWith('https://') ||
        promo.imageUrl.startsWith('http://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasImage)
            Image.network(
              promo.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _promoFallback(promo),
            )
          else
            _promoFallback(promo),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.78),
                  Colors.black.withValues(alpha: 0.08),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  promo.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  promo.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (promo.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    promo.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
                if (promo.action.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    promo.action,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoFallback(PromotionRecord promo) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kBlue, kDarkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.all(24),
      child: const Icon(
        Icons.campaign_rounded,
        color: Colors.white24,
        size: 88,
      ),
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

  // ---------------------------------------------------------
  // RECENT TRANSACTIONS
  // ---------------------------------------------------------

  Widget _transactions() {
    return Container(
      decoration: BoxDecoration(
        color: cCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: StreamBuilder<List<TxnItem>>(
        stream: _recentStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _txnMessage('Could not load transactions');
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            );
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return _txnMessage('No transactions yet');
          }

          return Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                TxnRow(item: items[i]),

                if (i != items.length - 1)
                  Divider(
                    height: 1,
                    color: isDarkMode
                        ? Colors.white12
                        : Colors.grey.shade200,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _txnMessage(String text) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: _muted,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // BOTTOM NAVIGATION
  // ---------------------------------------------------------

  Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: cCard,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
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
            _navItem(
              1,
              Icons.account_balance_wallet_outlined,
              'Wallet',
            ),
            _centerItem(),
            _navItem(3, Icons.history_rounded, 'History'),
            _navItem(4, Icons.settings_outlined, 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    String label,
  ) {
    final selected = _currentIndex == index;

    return InkWell(
      onTap: () => _changeTab(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26,
              color: selected ? kBlue : cText,
            ),

            const SizedBox(height: 2),

            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? kBlue : cText,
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
      onTap: () => _changeTab(2),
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
                color: selected ? kBlue : cText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // WALLET PLACEHOLDER
  // ---------------------------------------------------------

  Widget _placeholder(String title) {
    return Center(
      child: Text(
        '$title - coming soon',
        style: TextStyle(
          fontSize: 18,
          color: cText,
        ),
      ),
    );
  }
}