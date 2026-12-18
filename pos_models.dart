class Product {
  final String id;
  String name;
  String sku;
  String category;
  double price;
  double cost;
  int stock;
  String icon;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    this.cost = 0,
    required this.stock,
    this.icon = '📦',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'sku': sku,
        'category': category,
        'price': price,
        'cost': cost,
        'stock': stock,
        'icon': icon,
      };

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'] as String,
        name: m['name'] as String,
        sku: m['sku'] as String,
        category: m['category'] as String,
        price: (m['price'] as num).toDouble(),
        cost: (m['cost'] as num?)?.toDouble() ?? 0,
        stock: (m['stock'] as num).toInt(),
        icon: (m['icon'] as String?) ?? '📦',
      );
}

class CartItem {
  final Product product;
  int qty;

  CartItem({required this.product, this.qty = 1});

  double get lineTotal => product.price * qty;
}

class OrderRecord {
  final String id;
  final String receiptNo;
  final DateTime createdAt;
  final String customer;
  final String paymentMethod;
  final List<OrderLine> items;
  final double subtotal;
  final double discount;
  final double taxRate;
  final double tax;
  final double total;
  final double cashReceived;
  final double changeDue;
  String status; // 'Completed' or 'Refunded'

  OrderRecord({
    required this.id,
    required this.receiptNo,
    required this.createdAt,
    required this.customer,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.taxRate,
    required this.tax,
    required this.total,
    required this.cashReceived,
    required this.changeDue,
    this.status = 'Completed',
  });

  int get totalItems => items.fold(0, (s, i) => s + i.qty);

  Map<String, dynamic> toMap() => {
        'id': id,
        'receiptNo': receiptNo,
        'createdAt': createdAt.toIso8601String(),
        'customer': customer,
        'paymentMethod': paymentMethod,
        'subtotal': subtotal,
        'discount': discount,
        'taxRate': taxRate,
        'tax': tax,
        'total': total,
        'cashReceived': cashReceived,
        'changeDue': changeDue,
        'status': status,
      };
}

class OrderLine {
  final String productId;
  final String name;
  final String category;
  final double price;
  final double cost;
  final int qty;

  OrderLine({
    required this.productId,
    required this.name,
    required this.category,
    required this.price,
    required this.cost,
    required this.qty,
  });

  double get lineTotal => price * qty;

  Map<String, dynamic> toMap(String orderId) => {
        'orderId': orderId,
        'productId': productId,
        'name': name,
        'category': category,
        'price': price,
        'cost': cost,
        'qty': qty,
      };
}

class BusinessSettings {
  String businessName;
  String address;
  String phone;
  String currency;
  double taxRate;

  BusinessSettings({
    this.businessName = 'Shwe Retail POS',
    this.address = '78th Street, Chanayethazan',
    this.phone = '+95 9 400 123 456',
    this.currency = 'MMK',
    this.taxRate = 5.0,
  });
}
