import 'package:cloud_firestore/cloud_firestore.dart';

/// Read-only models matching the catalogue documents managed by the KizzPay
/// web admin panel. These models deliberately contain no purchase logic.

class CatalogServiceRecord {
  const CatalogServiceRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
    required this.keywords,
    required this.status,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String icon;
  final String keywords;
  final String status;
  final int sortOrder;

  factory CatalogServiceRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return CatalogServiceRecord(
      id: document.id,
      name: _string(data['name']),
      category: _string(data['category']),
      description: _string(data['description']),
      icon: _string(data['icon'], fallback: 'Smartphone'),
      keywords: _string(data['keywords']),
      status: _string(data['status'], fallback: 'coming_soon'),
      sortOrder: _int(data['sortOrder']),
    );
  }
}

class AirtimeNetworkRecord {
  const AirtimeNetworkRecord({
    required this.id,
    required this.name,
    required this.code,
    required this.logoUrl,
    required this.prefixes,
    required this.status,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String code;
  final String logoUrl;
  final List<String> prefixes;
  final String status;
  final int sortOrder;

  bool get isAvailable => status == 'active';

  factory AirtimeNetworkRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final rawPrefixes = data['prefixes'];
    final status = _string(
      data['status'],
      fallback: data['active'] == true ? 'active' : 'disabled',
    );

    return AirtimeNetworkRecord(
      id: document.id,
      name: _string(data['name']),
      code: _string(data['code']).toUpperCase(),
      logoUrl: _string(data['logoUrl']),
      prefixes: rawPrefixes is List
          ? rawPrefixes.map((value) => value.toString()).toList()
          : const [],
      status: status,
      sortOrder: _int(data['sortOrder']),
    );
  }
}

class DataPlanRecord {
  const DataPlanRecord({
    required this.id,
    required this.networkId,
    required this.networkCode,
    required this.networkName,
    required this.name,
    required this.dataAmount,
    required this.validity,
    required this.price,
    required this.category,
    required this.categoryLabel,
    required this.categoryOrder,
    required this.description,
    required this.featured,
    required this.sortOrder,
    required this.status,
  });

  final String id;
  final String networkId;
  final String networkCode;
  final String networkName;
  final String name;
  final String dataAmount;
  final String validity;
  final num price;
  final String category;
  final String categoryLabel;
  final int categoryOrder;
  final String description;
  final bool featured;
  final int sortOrder;
  final String status;

  factory DataPlanRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final rawCategory = _string(data['category']);
    return DataPlanRecord(
      id: document.id,
      networkId: _string(data['networkId']),
      networkCode: _string(data['networkCode'] ?? data['code']).toUpperCase(),
      networkName: _string(data['networkName']),
      name: _string(data['name']),
      dataAmount: _string(data['dataAmount'] ?? data['volume']),
      validity: _string(data['validity']),
      price: _number(data['price']),
      category: rawCategory.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), ''),
      categoryLabel: _string(
        data['categoryLabel'],
        fallback: rawCategory.replaceAll(RegExp(r'[_-]+'), ' '),
      ),
      categoryOrder: _int(data['categoryOrder']),
      description: _string(data['description']),
      featured: data['featured'] == true,
      sortOrder: _int(data['sortOrder']),
      status: _string(data['status'], fallback: 'disabled'),
    );
  }
}

class PromotionRecord {
  const PromotionRecord({
    required this.id,
    required this.label,
    required this.title,
    required this.description,
    required this.action,
    required this.imageUrl,
    required this.linkUrl,
    required this.placement,
    required this.order,
    required this.active,
  });

  final String id;
  final String label;
  final String title;
  final String description;
  final String action;
  final String imageUrl;
  final String linkUrl;
  final String placement;
  final int order;
  final bool active;

  bool appearsOn(String page) =>
      placement == 'both' || placement == page;

  factory PromotionRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return PromotionRecord(
      id: document.id,
      label: _string(data['label'], fallback: 'KIZZPAY OFFER'),
      title: _string(data['title']),
      description: _string(data['description']),
      action: _string(data['action'], fallback: 'Explore offer'),
      imageUrl: _string(data['imageUrl']),
      linkUrl: _string(data['linkUrl']),
      placement: _string(data['placement'], fallback: 'dashboard'),
      order: _int(data['order']),
      active: data['active'] == true,
    );
  }
}

String _string(dynamic value, {String fallback = ''}) =>
    value == null ? fallback : value.toString();

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

num _number(dynamic value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}
