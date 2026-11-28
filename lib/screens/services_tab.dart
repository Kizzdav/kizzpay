import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Services',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: kText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Everything you can do with KizzPay',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 18),
        for (final group in kServiceGroups) ...[
          _section(context, group),
          const SizedBox(height: 18),
        ],
      ],
    );
  }

  Widget _section(BuildContext context, String group) {
    final items = kServices.where((s) => s.group == group).toList();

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
}