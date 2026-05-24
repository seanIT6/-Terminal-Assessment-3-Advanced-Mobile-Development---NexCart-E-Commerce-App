import 'dart:convert';

class OrderRecord {
  const OrderRecord({
    this.id,
    required this.itemCount,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.address = '',
    this.shippingMethod = 'Door-to-Door Delivery',
    this.productProtection = false,
    this.messageSeller = '',
    this.eReceipt = true,
    this.itemsJson = '[]',
    this.installmentMonths,
    this.subtotal = 0,
    this.discount = 0,
  });

  final int? id;
  final int itemCount;
  final double total;
  final String paymentMethod;
  final String status;
  final int createdAt;
  final String address;
  final String shippingMethod;
  final bool productProtection;
  final String messageSeller;
  final bool eReceipt;
  final String itemsJson;
  final String? installmentMonths;
  final double subtotal;
  final double discount;

  static const statusToPay = 'to_pay';
  static const statusToShip = 'to_ship';
  static const statusToReceive = 'to_receive';
  static const statusToRate = 'to_rate';

  List<Map<String, dynamic>> get itemSummaries {
    try {
      final list = jsonDecode(itemsJson) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'item_count': itemCount,
      'total': total,
      'payment_method': paymentMethod,
      'status': status,
      'created_at': createdAt,
      'address': address,
      'shipping_method': shippingMethod,
      'product_protection': productProtection ? 1 : 0,
      'message_seller': messageSeller,
      'e_receipt': eReceipt ? 1 : 0,
      'items_json': itemsJson,
      'installment_months': installmentMonths,
      'subtotal': subtotal,
      'discount': discount,
    };
  }

  static OrderRecord fromMap(Map<String, Object?> map) {
    return OrderRecord(
      id: map['id'] as int?,
      itemCount: (map['item_count'] as num).toInt(),
      total: (map['total'] as num).toDouble(),
      paymentMethod: (map['payment_method'] ?? 'Cash on Delivery').toString(),
      status: (map['status'] ?? statusToPay).toString(),
      createdAt: (map['created_at'] as num).toInt(),
      address: (map['address'] ?? '').toString(),
      shippingMethod: (map['shipping_method'] ?? 'Door-to-Door Delivery').toString(),
      productProtection: (map['product_protection'] as int? ?? 0) == 1,
      messageSeller: (map['message_seller'] ?? '').toString(),
      eReceipt: (map['e_receipt'] as int? ?? 1) == 1,
      itemsJson: (map['items_json'] ?? '[]').toString(),
      installmentMonths: map['installment_months'] as String?,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
    );
  }
}
