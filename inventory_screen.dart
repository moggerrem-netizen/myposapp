import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pos_models.dart';
import '../providers/pos_provider.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  void _showProductDialog(BuildContext context, PosProvider pos, {Product? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Beverages');
    final priceCtrl = TextEditingController(text: existing?.price.toStringAsFixed(0) ?? '');
    final costCtrl = TextEditingController(text: existing?.cost.toStringAsFixed(0) ?? '0');
    final stockCtrl = TextEditingController(text: existing?.stock.toString() ?? '20');
    final iconCtrl = TextEditingController(text: existing?.icon ?? '📦');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Add Product' : 'Edit Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: skuCtrl, decoration: const InputDecoration(labelText: 'SKU')),
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price')),
              TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cost')),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock')),
              TextField(controller: iconCtrl, decoration: const InputDecoration(labelText: 'Emoji Icon')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final prod = Product(
                id: existing?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                sku: skuCtrl.text.trim().toUpperCase(),
                category: catCtrl.text.trim(),
                price: double.tryParse(priceCtrl.text) ?? 0,
                cost: double.tryParse(costCtrl.text) ?? 0,
                stock: int.tryParse(stockCtrl.text) ?? 0,
                icon: iconCtrl.text.trim().isEmpty ? '📦' : iconCtrl.text.trim(),
              );
              if (prod.name.isNotEmpty) {
                pos.addOrUpdateProduct(prod);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(context, pos),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: pos.products.length,
        separatorBuilder: (_, __) => const SizedBox(height: 6),
        itemBuilder: (_, idx) {
          final p = pos.products[idx];
          return Card(
            child: ListTile(
              leading: Text(p.icon, style: const TextStyle(fontSize: 26)),
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${p.sku} • ${p.category} • ${pos.formatMoney(p.price)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    label: Text('${p.stock}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: p.stock <= 10 ? Colors.amber.shade100 : Colors.green.shade50,
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'restock') pos.restockProduct(p.id, 10);
                      if (val == 'edit') _showProductDialog(context, pos, existing: p);
                      if (val == 'delete') pos.deleteProduct(p.id);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'restock', child: Text('Restock +10')),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
