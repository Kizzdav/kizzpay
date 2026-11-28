import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/reusable_widgets/service_widgets.dart';
import 'package:sign_in/reusable_widgets/txn_widgets.dart';
import 'package:sign_in/services/transaction_service.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/utils/format.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  Stream<List<TxnItem>> _stream = const Stream.empty();
  int _filter = 0; // 0 all, 1 money in, 2 money out

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _stream = TransactionService.watch(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'History',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: kText,
                ),
              ),
              const SizedBox(height: 14),
              _filters(),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<TxnItem>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _message(Icons.error_outline, 'Could not load history');
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = snapshot.data!.where((t) {
                if (_filter == 1) return t.isCredit;
                if (_filter == 2) return !t.isCredit;
                return true;
              }).toList();

              if (items.isEmpty) {
                return _message(
                  Icons.receipt_long_rounded,
                  'No transactions yet',
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: _sections(items),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _filters() {
    const labels = ['All', 'Money in', 'Money out'];
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = _filter == i;
        return GestureDetector(
          onTap: () {
            setState(() {
              _filter = i;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? kBlue : kSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              labels[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : kBlue,
              ),
            ),
          ),
        );
      }),
    );
  }

  // Groups the list under Today, Yesterday and date headings.
  List<Widget> _sections(List<TxnItem> items) {
    final result = <Widget>[];
    String? currentLabel;
    var group = <TxnItem>[];

    void flush() {
      if (group.isEmpty) return;
      result.add(
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            currentLabel ?? '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      );
      result.add(_card(group));
      group = <TxnItem>[];
    }

    for (final item in items) {
      final label = dayLabel(item.createdAt);
      if (label != currentLabel) {
        flush();
        currentLabel = label;
      }
      group.add(item);
    }
    flush();

    return result;
  }

  Widget _card(List<TxnItem> group) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: cardShadow(),
      ),
      child: Column(
        children: [
          for (int i = 0; i < group.length; i++) ...[
            TxnRow(item: group[i]),
            if (i != group.length - 1)
              Divider(height: 1, color: Colors.grey.shade200),
          ],
        ],
      ),
    );
  }

  Widget _message(IconData icon, String text) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: kBlue.withValues(alpha: 0.4)),
          const SizedBox(height: 10),
          Text(text, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}