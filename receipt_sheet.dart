import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/pos_models.dart';
import '../providers/pos_provider.dart';

class ReceiptSheet extends StatelessWidget {
  final OrderRecord order;
  final PosProvider pos;

  const ReceiptSheet({super.key, required this.order, required this.pos});

  String _receiptText() {
    final buf = StringBuffer()
      ..writeln(pos.settings.businessName)
      ..writeln(pos.settings.address)
      ..writeln(pos.settings.phone)
      ..writeln('------------------------------')
      ..writeln('Receipt: ${order.receiptNo}')
      ..writeln('Date: ${DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt)}')
      ..writeln('Customer: ${order.customer}')
      ..writeln('Payment: ${order.paymentMethod}')
      ..writeln('------------------------------');
    for (final item in order.items) {
      buf.writeln('${item.name} x${item.qty}  ${pos.formatMoney(item.lineTotal)}');
    }
    buf
      ..writeln('------------------------------')
      ..writeln('Subtotal: ${pos.formatMoney(order.subtotal)}');
    if (order.discount > 0) {
      buf.writeln('Discount: -${pos.formatMoney(order.discount)}');
    }
    buf
      ..writeln('Tax (${order.taxRate.toStringAsFixed(0)}%): ${pos.formatMoney(order.tax)}')
      ..writeln('TOTAL: ${pos.formatMoney(order.total)}');
    if (order.paymentMethod == 'Cash') {
      buf
        ..writeln('Cash Paid: ${pos.formatMoney(order.cashReceived)}')
        ..writeln('Change: ${pos.formatMoney(order.changeDue)}');
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text(pos.settings.businessName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${order.receiptNo} • ${DateFormat('MMM d, HH:mm').format(order.createdAt)}',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            if (order.status == 'Refunded')
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('*** REFUNDED ***', textAlign: TextAlign.center, style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            const Divider(height: 24),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: order.items
                    .map((i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text('${i.name}  x${i.qty}')),
                              Text(pos.formatMoney(i.lineTotal), style: const TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
            const Divider(height: 20),
            _row('Subtotal', pos.formatMoney(order.subtotal)),
            if (order.discount > 0) _row('Discount', '-${pos.formatMoney(order.discount)}', color: Colors.green),
            _row('Tax (${order.taxRate.toStringAsFixed(0)}%)', pos.formatMoney(order.tax)),
            const SizedBox(height: 6),
            _row('TOTAL', pos.formatMoney(order.total), bold: true, fontSize: 16),
            if (order.paymentMethod == 'Cash') ...[
              const SizedBox(height: 4),
              _row('Cash Paid', pos.formatMoney(order.cashReceived)),
              _row('Change Due', pos.formatMoney(order.changeDue), color: Colors.green),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _receiptText()));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Receipt copied to clipboard')));
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, double fontSize = 13, Color? color}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: fontSize, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: style), Text(value, style: style)]),
    );
  }
}
