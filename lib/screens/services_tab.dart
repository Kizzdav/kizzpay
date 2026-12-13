import 'package:flutter/material.dart';
import 'package:sign_in/models/shared_catalog_models.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/services/shared_catalog_service.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/utils/service_catalog.dart';

const Map<String, IconData> _groupIcons = {
  'Airtime & Data': Icons.phone_android_rounded,
  'Bills & Utilities': Icons.receipt_long_rounded,
  'Digital & Fun': Icons.sports_esports_rounded,
  'More': Icons.apps_rounded,
};

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  static final SharedCatalogService _catalog = SharedCatalogService();
  static final Stream<List<CatalogServiceRecord>> _servicesStream =
      _catalog.watchServices();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CatalogServiceRecord>>(
      stream: _servicesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildStaticCatalogue(context);
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final records = snapshot.data ?? const <CatalogServiceRecord>[];
        if (records.isEmpty) {
          // Keep the existing service menu visible until the admin catalogue
          // has been populated in the shared Firebase project.
          return _buildStaticCatalogue(context);
        }

        final visibleRecords = records
            .where((record) =>
                record.status == 'active' || record.status == 'coming_soon')
            .toList();

        final grouped = <String, List<ServiceItem>>{};
        for (final record in visibleRecords) {
          final route = _routeFor(record.name);
          final canOpen = record.status == 'active' && route?.page != null;
          final item = ServiceItem(
            record.name,
            _iconFor(record.icon, route?.icon),
            record.category.isEmpty ? 'More' : record.category,
            page: canOpen ? route!.page : null,
            quick: route?.quick ?? false,
            minTier: route?.minTier ?? 1,
          );
          grouped.putIfAbsent(item.group, () => []).add(item);
        }

        final groups = grouped.keys.toList()
          ..sort((a, b) => _groupOrder(a).compareTo(_groupOrder(b)));

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _heading(context),
            const SizedBox(height: 18),
            if (groups.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'No services are currently available.',
                  style: TextStyle(color: cText),
                ),
              ),
            for (final group in groups) ...[
              _section(context, group, grouped[group]!),
              const SizedBox(height: 18),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStaticCatalogue(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _heading(context),
        const SizedBox(height: 18),
        for (final group in kServiceGroups) ...[
          _section(
            context,
            group,
            kServices.where((service) => service.group == group).toList(),
          ),
          const SizedBox(height: 18),
        ],
      ],
    );
  }

  Widget _heading(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Services',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: cText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Everything you can do with KizzPay',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String group,
    List<ServiceItem> items,
  ) {
    return SectionCard(
      icon: _groupIcons[group] ?? Icons.apps_rounded,
      title: group,
      subtitle: '${items.length} services',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          mainAxisExtent: 96,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return ServiceTile(
            label: item.name,
            icon: item.icon,
            soon: item.soon,
            flat: true,
            onTap: () => openService(context, item),
          );
        },
      ),
    );
  }

  ServiceItem? _routeFor(String name) {
    final key = _normalize(name);
    final aliases = <String, String>{
      'mobiledata': 'data',
      'gaming': 'games',
      'sportsbetting': 'betting',
      'tvsubscription': 'cabletv',
      'cabletelevision': 'cabletv',
    };
    final wanted = aliases[key] ?? key;

    for (final item in kServices) {
      if (_normalize(item.name) == wanted) return item;
    }
    return null;
  }

  String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  IconData _iconFor(String name, IconData? fallback) {
    switch (name.toLowerCase()) {
      case 'smartphone':
      case 'phone':
        return Icons.phone_android_rounded;
      case 'wifi':
        return Icons.wifi_rounded;
      case 'zap':
      case 'bolt':
        return Icons.bolt_rounded;
      case 'tv':
      case 'livetv':
        return Icons.live_tv_rounded;
      case 'gift':
      case 'giftcard':
        return Icons.card_giftcard_rounded;
      case 'gamepad':
      case 'games':
        return Icons.sports_esports_rounded;
      case 'globe':
      case 'public':
        return Icons.public_rounded;
      case 'plane':
      case 'flight':
        return Icons.flight_takeoff_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'sms':
        return Icons.sms_rounded;
      case 'receipt':
        return Icons.receipt_long_rounded;
      case 'shield':
        return Icons.health_and_safety_rounded;
      case 'arrowsleftright':
        return Icons.swap_horiz_rounded;
      default:
        return fallback ?? Icons.apps_rounded;
    }
  }

  int _groupOrder(String group) {
    const order = ['Airtime & Data', 'Bills & Utilities', 'Digital & Fun', 'More'];
    final index = order.indexOf(group);
    return index < 0 ? order.length : index;
  }
}
