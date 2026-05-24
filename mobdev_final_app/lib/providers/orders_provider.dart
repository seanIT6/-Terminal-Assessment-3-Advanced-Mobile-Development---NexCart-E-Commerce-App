import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/cart_line.dart';
import '../models/order_record.dart';
import '../services/database_helper.dart';
import '../utils/order_status_util.dart';

class OrderPlaceResult {
  const OrderPlaceResult({this.error, this.orderId, this.status});

  final String? error;
  final int? orderId;
  final String? status;
}

class OrdersProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<OrderRecord> _orders = [];
  bool _loading = false;
  String? _error;

  List<OrderRecord> get orders => List.unmodifiable(_orders);
  bool get isLoading => _loading;
  String? get error => _error;

  List<OrderRecord> byStatus(String status) =>
      _orders.where((o) => o.status == status).toList();

  Future<void> loadOrders() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _orders = await _db.getOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<OrderPlaceResult> placeOrder({
    required List<CartLine> lines,
    required double subtotal,
    required double discount,
    required double total,
    required String paymentMethod,
    required String address,
    required String shippingMethod,
    required bool productProtection,
    required String messageSeller,
    required bool eReceipt,
    String? installmentMonths,
  }) async {
    if (lines.isEmpty) {
      return const OrderPlaceResult(error: 'No items selected');
    }
    if (address.trim().isEmpty) {
      return const OrderPlaceResult(error: 'Delivery address is required');
    }
    if (paymentMethod.trim().isEmpty) {
      return const OrderPlaceResult(error: 'Please select a payment method');
    }

    final status = OrderStatusUtil.initialStatusForPayment(paymentMethod);

    final itemsJson = jsonEncode(
      lines
          .map(
            (line) => {
              'id': line.product.id,
              'title': line.product.title,
              'price': line.product.price,
              'image': line.product.image,
              'quantity': line.quantity,
            },
          )
          .toList(),
    );

    final unitCount = lines.fold<int>(0, (sum, l) => sum + l.quantity);

    try {
      final id = await _db.insertOrder(
        OrderRecord(
          itemCount: unitCount,
          total: total,
          paymentMethod: paymentMethod,
          status: status,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          address: address.trim(),
          shippingMethod: shippingMethod,
          productProtection: productProtection,
          messageSeller: messageSeller.trim(),
          eReceipt: eReceipt,
          itemsJson: itemsJson,
          installmentMonths: installmentMonths,
          subtotal: subtotal,
          discount: discount,
        ),
      );
      await loadOrders();
      return OrderPlaceResult(orderId: id, status: status);
    } catch (e) {
      return OrderPlaceResult(error: e.toString());
    }
  }

  Future<void> advanceStatus(int id, String currentStatus) async {
    String next;
    switch (currentStatus) {
      case OrderRecord.statusToPay:
        next = OrderRecord.statusToShip;
      case OrderRecord.statusToShip:
        next = OrderRecord.statusToReceive;
      case OrderRecord.statusToReceive:
        next = OrderRecord.statusToRate;
      default:
        return;
    }
    await _db.updateOrderStatus(id, next);
    await loadOrders();
  }

  Future<void> deleteOrder(int id) async {
    await _db.deleteOrder(id);
    await loadOrders();
  }
}
