import 'cart_line.dart';
import '../utils/checkout_math.dart';

/// Checkout data carried into store chat for order confirmation.
class PendingCheckout {
  const PendingCheckout({
    required this.lines,
    required this.breakdown,
    required this.paymentMethodLabel,
    required this.address,
    required this.shippingMethod,
    required this.productProtection,
    required this.messageSeller,
    required this.eReceipt,
    required this.installmentMonths,
    required this.coinsUsed,
    required this.storeName,
    required this.cartVoucher,
  });

  final List<CartLine> lines;
  final CheckoutBreakdown breakdown;
  final String paymentMethodLabel;
  final String address;
  final String shippingMethod;
  final bool productProtection;
  final String messageSeller;
  final bool eReceipt;
  final String? installmentMonths;
  final double coinsUsed;
  final String storeName;
  final String? cartVoucher;

  double get merchandiseBase =>
      lines.fold(0.0, (sum, line) => sum + line.lineTotal);

  double get totalAfterCoins => breakdown.totalPayment - coinsUsed;
}
