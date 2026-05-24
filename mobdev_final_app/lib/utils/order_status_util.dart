import '../models/order_record.dart';

class OrderStatusUtil {
  OrderStatusUtil._();

  /// Cash on Delivery → To Pay; all other methods → To Ship (paid / processing).
  static String initialStatusForPayment(String paymentMethodLabel) {
    final m = paymentMethodLabel.toLowerCase();
    if (m.contains('cash on delivery')) {
      return OrderRecord.statusToPay;
    }
    return OrderRecord.statusToShip;
  }
}
