import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/pos_provider.dart';
import '../widgets/receipt_sheet.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Orders & Receipts')),
      body: pos.orders.isEmpty
          ? const Center(child: Text('No sales recorded yet. Complete a sale in Register.'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: pos.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final o = pos.orders[idx];
                return Card(
                  child: ListTile(
                    title: Text('${o.receiptNo} • ${pos.formatMoney(o.total)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${o.customer} • ${o.paymentMethod} • ${DateFormat('MMM d, HH:mm').format(o.createdAt)}'),
                    trailing: o.status == 'Refunded'
                        ? const Chip(label: Text('Refunded'), backgroundColor: Color(0xFFFFEBEE))
                        : TextButton(
                            onPressed: () => pos.refundOrder(o),
                            child: const Text('Refund', style: TextStyle(color: Colors.red)),
                          ),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                      builder: (_) => ReceiptSheet(order: o, pos: pos),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
