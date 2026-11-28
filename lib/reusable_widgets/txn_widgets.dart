import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_in/services/transaction_service.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/utils/format.dart';

const Color _green = Color(0xFF1DB954);

IconData categoryIcon(String category) {
  switch (category) {
    case 'airtime':
      return Icons.phone_android_rounded;
    case 'data':
      return Icons.language_rounded;
    case 'electricity':
      return Icons.bolt_rounded;
    case 'cable':
      return Icons.live_tv_rounded;
    case 'giftcard':
      return Icons.card_giftcard_rounded;
    case 'game':
      return Icons.sports_esports_rounded;
    case 'number':
      return Icons.public_rounded;
    case 'funding':
      return Icons.account_balance_wallet_rounded;
    default:
      return Icons.receipt_long_rounded;
  }
}

String statusLabel(String status) {
  switch (status) {
    case 'pending':
      return 'Pending';
    case 'failed':
      return 'Failed';
    case 'demo':
      return 'Demo';
    default:
      return 'Successful';
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'pending':
      return const Color(0xFFFF9F1C);
    case 'failed':
      return const Color(0xFFE53935);
    case 'demo':
      return kBlue;
    default:
      return _green;
  }
}

class TxnRow extends StatelessWidget {
  final TxnItem item;

  const TxnRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final credit = item.isCredit;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showTxnDetails(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: credit ? _green : kBlue,
              child: Icon(
                categoryIcon(item.category),
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  if (item.status != 'success') ...[
                    const SizedBox(height: 4),
                    _chip(item.status),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${credit ? '+' : '-'} ${nairaFromKobo(item.amountKobo)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: credit ? Colors.green.shade700 : kText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  txnTime(item.createdAt),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusLabel(status),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

void showTxnDetails(BuildContext context, TxnItem item) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Transaction details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: kText,
                ),
              ),
              const SizedBox(height: 16),
              _detail('Type', item.isCredit ? 'Money in' : 'Money out'),
              _detail('Description', item.title),
              if (item.subtitle.isNotEmpty) _detail('Details', item.subtitle),
              _detail('Amount', nairaFromKobo(item.amountKobo)),
              _detail('Status', statusLabel(item.status)),
              _detail('Date', txnTime(item.createdAt)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Reference',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    Row(
                      children: [
                        Text(
                          item.reference.length > 12
                              ? '${item.reference.substring(0, 12)}...'
                              : item.reference,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: kText,
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: item.reference),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Reference copied')),
                            );
                          },
                          child: const Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: kBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _detail(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700, color: kText),
          ),
        ),
      ],
    ),
  );
}