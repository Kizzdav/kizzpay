import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/shared_catalog_models.dart';

/// Read-only access to the catalogue collections owned by the KizzPay admin
/// panel. This service does not perform airtime/data purchases or wallet
/// operations.
class SharedCatalogService {
  SharedCatalogService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<CatalogServiceRecord>> watchServices() {
    return _firestore.collection('serviceCatalog').snapshots().map((snapshot) {
      final records = snapshot.docs
          .map(CatalogServiceRecord.fromDocument)
          .where((item) =>
              item.name.isNotEmpty &&
              (item.status == 'active' || item.status == 'coming_soon'))
          .toList();

      records.sort((a, b) {
        final categoryComparison =
            _categoryOrder(a.category).compareTo(_categoryOrder(b.category));
        if (categoryComparison != 0) return categoryComparison;
        final orderComparison = a.sortOrder.compareTo(b.sortOrder);
        return orderComparison != 0
            ? orderComparison
            : a.name.compareTo(b.name);
      });
      return records;
    });
  }

  /// Only active networks are returned for a transaction form.
  /// Coming-soon networks remain in Firestore but cannot be selected to buy.
  Stream<List<AirtimeNetworkRecord>> watchActiveAirtimeNetworks() {
    return _firestore.collection('airtimeNetworks').snapshots().map((snapshot) {
      final records = snapshot.docs
          .map(AirtimeNetworkRecord.fromDocument)
          .where((item) => item.name.isNotEmpty && item.isAvailable)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return records;
    });
  }

  Stream<List<DataPlanRecord>> watchActiveDataPlans({
    String? networkId,
    String? networkCode,
    String? category,
  }) {
    final normalizedCode = networkCode?.trim().toUpperCase();
    final normalizedCategory = category
        ?.trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

    return _firestore.collection('dataPlans').snapshots().map((snapshot) {
      final records = snapshot.docs
          .map(DataPlanRecord.fromDocument)
          .where((plan) {
        final matchesNetwork = (networkId == null || networkId.isEmpty) &&
                (normalizedCode == null || normalizedCode.isEmpty) ||
            (networkId != null &&
                networkId.isNotEmpty &&
                plan.networkId == networkId) ||
            (normalizedCode != null &&
                normalizedCode.isNotEmpty &&
                plan.networkCode == normalizedCode);

        return plan.status == 'active' &&
            plan.name.isNotEmpty &&
            plan.dataAmount.isNotEmpty &&
            plan.price > 0 &&
            matchesNetwork &&
            (normalizedCategory == null ||
                normalizedCategory.isEmpty ||
                plan.category == normalizedCategory);
      }).toList();

      records.sort((a, b) {
        final featuredComparison =
            (b.featured ? 1 : 0).compareTo(a.featured ? 1 : 0);
        if (featuredComparison != 0) return featuredComparison;
        final orderComparison = a.sortOrder.compareTo(b.sortOrder);
        return orderComparison != 0
            ? orderComparison
            : a.price.compareTo(b.price);
      });
      return records;
    });
  }

  Stream<List<PromotionRecord>> watchPromotions({String page = 'dashboard'}) {
    return _firestore.collection('promotions').snapshots().map((snapshot) {
      final records = snapshot.docs
          .map(PromotionRecord.fromDocument)
          .where((item) =>
              item.active && item.title.isNotEmpty && item.appearsOn(page))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      return records;
    });
  }

  int _categoryOrder(String category) {
    const categories = [
      'Airtime & Data',
      'Bills & Utilities',
      'Digital & Fun',
      'More',
    ];
    final index = categories.indexOf(category);
    return index < 0 ? categories.length : index;
  }
}
