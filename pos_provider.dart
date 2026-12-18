import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/pos_models.dart';

class PosProvider extends ChangeNotifier {
  final BusinessSettings settings = BusinessSettings();

  final List<Product> products = [
    Product(id: 'p1', name: 'Myanmar Milk Tea', sku: 'BEV-001', category: 'Beverages', price: 2000, cost: 800, stock: 45, icon: '🧋'),
    Product(id: 'p2', name: 'Iced Americano', sku: 'BEV-002', category: 'Beverages', price: 3500, cost: 1200, stock: 38, icon: '☕'),
    Product(id: 'p3', name: 'Fresh Lime Juice', sku: 'BEV-003', category: 'Beverages', price: 2500, cost: 900, stock: 28, icon: '🍋'),
    Product(id: 'p4', name: 'Bottled Water 600ml', sku: 'BEV-004', category: 'Beverages', price: 600, cost: 300, stock: 80, icon: '💧'),
    Product(id: 'p5', name: 'Shan Noodles', sku: 'FOD-001', category: 'Food', price: 4500, cost: 2000, stock: 22, icon: '🍜'),
    Product(id: 'p6', name: 'Chicken Fried Rice', sku: 'FOD-002', category: 'Food', price: 6000, cost: 2800, stock: 18, icon: '🍛'),
    Product(id: 'p7', name: 'Butter Croissant', sku: 'FOD-003', category: 'Food', price: 3500, cost: 1600, stock: 9, icon: '🥐'),
    Product(id: 'p8', name: 'Cotton Tote Bag', sku: 'RET-001', category: 'Retail', price: 8500, cost: 4500, stock: 14, icon: '🛍️'),
    Product(id: 'p9', name: 'Ceramic Mug', sku: 'RET-002', category: 'Retail', price: 12000, cost: 6500, stock: 7, icon: '🥤'),
    Product(id: 'p10', name: 'Gift Wrapping', sku: 'SRV-001', category: 'Services', price: 1500, cost: 300, stock: 99, icon: '🎁'),
  ];

  final List<CartItem> cart = [];
  final List<OrderRecord> orders = [];

  double discountValue = 0;
  bool discountIsPercent = true;
  bool applyTax = true;
  String paymentMethod = 'Cash';
  String customerName = '';

  String formatMoney(double amount) {
    if (settings.currency == 'MMK') {
      return '${NumberFormat('#,##0').format(amount)} Ks';
    }
    if (settings.currency == 'THB') {
      return '฿${NumberFormat('#,##0').format(amount)}';
    }
    return '\$${NumberFormat('#,##0.00').format(amount)}';
  }

  List<String> get categories {
    final cats = products.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  int get cartCount => cart.fold(0, (s, item) => s + item.qty);

  double get subtotal => cart.fold(0.0, (s, item) => s + item.lineTotal);

  double get discountAmount {
    if (discountValue <= 0) return 0;
    if (discountIsPercent) {
      return subtotal * (discountValue.clamp(0, 100) / 100);
    }
    return discountValue.clamp(0, subtotal);
  }

  double get taxAmount {
    if (!applyTax) return 0;
    final taxable = (subtotal - discountAmount).clamp(0, double.infinity);
    return taxable * (settings.taxRate / 100);
  }

  double get grandTotal => (subtotal - discountAmount).clamp(0, double.infinity) + taxAmount;

  int quantityInCart(String productId) {
    final match = cart.where((c) => c.product.id == productId);
    return match.isEmpty ? 0 : match.first.qty;
  }

  bool addToCart(Product product) {
    final existing = cart.where((c) => c.product.id == product.id);
    if (existing.isNotEmpty) {
      if (existing.first.qty >= product.stock) return false;
      existing.first.qty++;
    } else {
      if (product.stock <= 0) return false;
      cart.add(CartItem(product: product));
    }
    notifyListeners();
    return true;
  }

  void updateCartQty(String productId, int delta) {
    final idx = cart.indexWhere((c) => c.product.id == productId);
    if (idx == -1) return;
    final nextQty = cart[idx].qty + delta;
    if (nextQty <= 0) {
      cart.removeAt(idx);
    } else if (nextQty <= cart[idx].product.stock) {
      cart[idx].qty = nextQty;
    }
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    discountValue = 0;
    customerName = '';
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    paymentMethod = method;
    notifyListeners();
  }

  void setTaxEnabled(bool enabled) {
    applyTax = enabled;
    notifyListeners();
  }

  void setDiscount(double value, bool isPercent) {
    discountValue = value < 0 ? 0 : value;
    discountIsPercent = isPercent;
    notifyListeners();
  }

  OrderRecord? completeSale({double? cashReceived}) {
    if (cart.isEmpty) return null;
    final total = grandTotal;
    final paid = paymentMethod == 'Cash' ? (cashReceived ?? total) : total;
    if (paid < total) return null;

    // Deduct stock
    for (final item in cart) {
      item.product.stock = (item.product.stock - item.qty).clamp(0, 999999);
    }

    final now = DateTime.now();
    final dateTag = DateFormat('yyMMdd').format(now);
    final receiptNo = 'POS-$dateTag-${(orders.length + 1).toString().padLeft(4, '0')}';

    final order = OrderRecord(
      id: 'ord_${now.millisecondsSinceEpoch}',
      receiptNo: receiptNo,
      createdAt: now,
      customer: customerName.trim().isEmpty ? 'Walk-in Customer' : customerName.trim(),
      paymentMethod: paymentMethod,
      items: cart
          .map((c) => OrderLine(
                productId: c.product.id,
                name: c.product.name,
                category: c.product.category,
                price: c.product.price,
                cost: c.product.cost,
                qty: c.qty,
              ))
          .toList(),
      subtotal: subtotal,
      discount: discountAmount,
      taxRate: applyTax ? settings.taxRate : 0,
      tax: taxAmount,
      total: total,
      cashReceived: paid,
      changeDue: paid - total,
    );

    orders.insert(0, order);
    cart.clear();
    discountValue = 0;
    customerName = '';
    notifyListeners();
    return order;
  }

  void refundOrder(OrderRecord order) {
    if (order.status == 'Refunded') return;
    order.status = 'Refunded';
    for (final line in order.items) {
      final matches = products.where((p) => p.id == line.productId);
      if (matches.isNotEmpty) {
        matches.first.stock += line.qty;
      }
    }
    notifyListeners();
  }

  void addOrUpdateProduct(Product product) {
    final idx = products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      products[idx] = product;
    } else {
      products.insert(0, product);
    }
    notifyListeners();
  }

  void restockProduct(String productId, int qty) {
    final matches = products.where((p) => p.id == productId);
    if (matches.isNotEmpty) {
      matches.first.stock += qty;
      notifyListeners();
    }
  }

  void deleteProduct(String productId) {
    products.removeWhere((p) => p.id == productId);
    cart.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  void updateSettings({
    required String businessName,
    required String address,
    required String phone,
    required String currency,
    required double taxRate,
  }) {
    settings.businessName = businessName;
    settings.address = address;
    settings.phone = phone;
    settings.currency = currency;
    settings.taxRate = taxRate;
    notifyListeners();
  }

  // Reports helpers
  List<OrderRecord> get completedOrders => orders.where((o) => o.status == 'Completed').toList();

  double get netRevenue => completedOrders.fold(0.0, (s, o) => s + o.total);

  double get estimatedGrossProfit {
    final totalCost = completedOrders.fold(
      0.0,
      (s, o) => s + o.items.fold(0.0, (ls, i) => ls + (i.cost * i.qty)),
    );
    return (netRevenue - totalCost).clamp(0, double.infinity);
  }

  double get averageOrderValue => completedOrders.isEmpty ? 0 : netRevenue / completedOrders.length;

  int get lowStockCount => products.where((p) => p.stock <= 10).length;

  Map<String, double> get revenueByPayment {
    final map = <String, double>{};
    for (final o in completedOrders) {
      map[o.paymentMethod] = (map[o.paymentMethod] ?? 0) + o.total;
    }
    return map;
  }

  Map<String, double> get revenueByCategory {
    final map = <String, double>{};
    for (final o in completedOrders) {
      for (final item in o.items) {
        map[item.category] = (map[item.category] ?? 0) + item.lineTotal;
      }
    }
    return map;
  }
}
