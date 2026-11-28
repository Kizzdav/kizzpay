import 'package:flutter/material.dart';
import 'package:sign_in/screens/airtime_screen.dart';
import 'package:sign_in/screens/cable_tv_screen.dart';
import 'package:sign_in/screens/data_screen.dart';
import 'package:sign_in/screens/electricity_screen.dart';
import 'package:sign_in/screens/foreign_numbers_screen.dart';
import 'package:sign_in/screens/games_screen.dart';
import 'package:sign_in/screens/gift_cards_screen.dart';
import 'package:sign_in/screens/kyc_screen.dart';
import 'package:sign_in/services/kyc_service.dart';

class ServiceItem {
  final String name;
  final IconData icon;
  final String group;
  final Widget Function()? page; // null means "coming soon"
  final bool quick; // true means it shows on the dashboard
  final int minTier; // the KYC level needed to open it

  ServiceItem(
    this.name,
    this.icon,
    this.group, {
    this.page,
    this.quick = false,
    this.minTier = 1,
  });

  bool get soon => page == null;
}

const List<String> kServiceGroups = [
  'Airtime & Data',
  'Bills & Utilities',
  'Digital & Fun',
  'More',
];

// The one list every screen reads from.
final List<ServiceItem> kServices = [
  ServiceItem('Airtime', Icons.phone_android_rounded, 'Airtime & Data',
      quick: true, page: () => const AirtimeScreen()),
  ServiceItem('Data', Icons.language_rounded, 'Airtime & Data',
      quick: true, page: () => const DataScreen()),
  ServiceItem('Electricity', Icons.bolt_rounded, 'Bills & Utilities',
      quick: true, page: () => const ElectricityScreen()),
  ServiceItem('Cable TV', Icons.live_tv_rounded, 'Bills & Utilities',
      quick: true, page: () => const CableTvScreen()),
  ServiceItem('Internet', Icons.wifi_rounded, 'Bills & Utilities'),
  ServiceItem('Insurance', Icons.health_and_safety_rounded, 'Bills & Utilities'),
  ServiceItem('Foreign Numbers', Icons.public_rounded, 'Digital & Fun',
      quick: true, page: () => const ForeignNumbersScreen()),
  ServiceItem('Gift Cards', Icons.card_giftcard_rounded, 'Digital & Fun',
      quick: true, minTier: 2, page: () => const GiftCardsScreen()),
  ServiceItem('Games', Icons.sports_esports_rounded, 'Digital & Fun',
      quick: true, page: () => const GamesScreen()),
  ServiceItem('Betting', Icons.sports_soccer_rounded, 'Digital & Fun'),
  ServiceItem('Exam Pins', Icons.school_rounded, 'More'),
  ServiceItem('Bulk SMS', Icons.sms_rounded, 'More'),
  ServiceItem('Flights', Icons.flight_takeoff_rounded, 'More'),
];

void openService(BuildContext context, ServiceItem item) {
  final builder = item.page;
  if (builder == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} is coming soon')),
    );
    return;
  }

  if (KycService.tier.value < item.minTier) {
    showKycRequired(context, item.minTier, item.name);
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => builder()),
  );
}