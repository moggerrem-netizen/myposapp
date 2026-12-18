import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pos_provider.dart';
import '../widgets/receipt_sheet.dart';

class PosRegisterScreen extends StatefulWidget {
  const PosRegisterScreen({super.key});

  @override
  State<PosRegisterScreen> createState() => _PosRegisterScreenState();
}

class _PosRegisterScreenState extends State<PosRegisterScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  void _openCartSheet(BuildContext context, PosProvider pos) {
    final cashCtrl = TextEditingController();
    final discountCtrl = TextEditingController(text: pos.discountValue > 0 ? pos.discountValue.toString() : '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Consumer<PosProvider>(
            builder: (context, p, _) {
              final total = p.grandTotal;
              final cashVal = double.tryParse(cashCtrl.text) ?? total;
              final change = (cashVal - total);
              return Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: SafeArea(
                  child: Container(
                    constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Current Sale (${p.cartCount})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            TextButton(
                              onPressed: p.cart.isEmpty
                                  ? null
                                  : () {
                                      p.clearCart();
                                      Navigator.pop(context);
                                    },
                              child: const Text('Clear', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                        const Divider(),
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: p.cart.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (_, idx) {
                              final item = p.cart[idx];
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Text(item.product.icon, style: const TextStyle(fontSize: 22)),
                                title: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(p.formatMoney(item.product.price)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, size: 22),
                                      onPressed: () => p.updateCartQty(item.product.id, -1),
                                    ),
                                    Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, size: 22),
                                      onPressed: () => p.updateCartQty(item.product.id, 1),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const Divider(),
                        Row(
                          children: [
                            const Text('Discount (%)'),
                            const Spacer(),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: discountCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.right,
                                decoration: const InputDecoration(isDense: true, border: OutlineInputBorder(), hintText: '0'),
                                onChanged: (v) => p.setDiscount(double.tryParse(v) ?? 0, true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'Cash', label: Text('Cash'), icon: Icon(Icons.payments, size: 16)),
                            ButtonSegment(value: 'Mobile Pay', label: Text('QR Pay'), icon: Icon(Icons.qr_code, size: 16)),
                            ButtonSegment(value: 'Card', label: Text('Card'), icon: Icon(Icons.credit_card, size: 16)),
                          ],
                          selected: {p.paymentMethod},
                          onSelectionChanged: (s) => p.setPaymentMethod(s.first),
                        ),
                        if (p.paymentMethod == 'Cash') ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: cashCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: 'Cash Received (optional for exact)',
                              border: const OutlineInputBorder(),
                              suffixText: change >= 0 ? 'Change: ${p.formatMoney(change)}' : 'Short!',
                            ),
                            onChanged: (_) => setSheetState(() {}),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('TOTAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            Text(p.formatMoney(total), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: p.cart.isEmpty
                              ? null
                              : () {
                                  final paid = cashCtrl.text.trim().isEmpty ? null : double.tryParse(cashCtrl.text.trim());
                                  final order = p.completeSale(cashReceived: paid);
                                  if (order == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cash received is less than total')));
                                    return;
                                  }
                                  Navigator.pop(context);
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                                    builder: (_) => ReceiptSheet(order: order, pos: p),
                                  );
                                },
                          icon: const Icon(Icons.check_circle),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text('Complete Sale', style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final categories = pos.categories;
    final filtered = pos.products.where((p) {
      final matchCat = _selectedCategory == 'All' || p.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchQ = q.isEmpty || p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(pos.settings.businessName)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search product or SKU...',
                isDense: true,
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final c = categories[idx];
                return ChoiceChip(
                  label: Text(c),
                  selected: c == _selectedCategory,
                  onSelected: (_) => setState(() => _selectedCategory = c),
                );
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.98,
              ),
              itemCount: filtered.length,
              itemBuilder: (_, idx) {
                final prod = filtered[idx];
                final inCart = pos.quantityInCart(prod.id);
                final remaining = prod.stock - inCart;
                final out = prod.stock <= 0;
                return Card(
                  elevation: inCart > 0 ? 2 : 0.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: inCart > 0 ? Theme.of(context).colorScheme.primary : Colors.grey.shade200),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: out
                        ? null
                        : () {
                            final ok = pos.addToCart(prod);
                            if (!ok) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Stock limit reached for ${prod.name}')));
                            }
                          },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(prod.icon, style: const TextStyle(fontSize: 28)),
                              if (inCart > 0)
                                CircleAvatar(
                                  radius: 12,
                                  child: Text('$inCart', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                          const Spacer(),
                          Text(prod.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(prod.sku, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(pos.formatMoney(prod.price), style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                              Text(out ? 'Out' : '$remaining', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: remaining <= 5 ? Colors.orange : Colors.grey.shade600)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: pos.cartCount > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton(
                  onPressed: () => _openCartSheet(context, pos),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('View Cart (${pos.cartCount} items)'),
                      Text(pos.formatMoney(pos.grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
