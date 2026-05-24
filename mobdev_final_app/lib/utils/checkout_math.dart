class CheckoutMath {
  CheckoutMath._();

  static const productProtectionRate = 0.05;
  static const shippingDoorToDoor = 49.0;
  static const shippingSelfPickup = 0.0;

  static const shopVoucherCode = 'SHOP5';
  static const shopVoucherRate = 0.05;

  static const shippingVoucherDiscount = 20.0;
  static const cashbackRate = 0.02;
  static const discountVoucherRate = 0.05;

  static double payLaterInterestRate(int months) {
    switch (months) {
      case 1:
        return 0.0;
      case 3:
        return 0.03;
      case 6:
        return 0.06;
      case 12:
        return 0.12;
      default:
        return 0.0;
    }
  }

  static CheckoutBreakdown calculate({
    required double merchandiseBase,
    required bool productProtection,
    required String shippingMethod,
    required bool shopVoucherApplied,
    required double cartVoucherDiscount,
    required bool shippingVoucher,
    required bool cashbackVoucher,
    required bool discountVoucher,
    required bool payLater,
    int? payLaterMonths,
    double coinsDiscount = 0,
  }) {
    final protection =
        productProtection ? merchandiseBase * productProtectionRate : 0;
    final merchandiseSubtotal = merchandiseBase + protection;

    final shippingSubtotal = shippingMethod == 'Door-to-Door Delivery'
        ? shippingDoorToDoor
        : shippingSelfPickup;

    final shippingDiscountSubtotal = shippingVoucher && shippingSubtotal > 0
        ? shippingVoucherDiscount.clamp(0.0, shippingSubtotal).toDouble()
        : 0.0;

    var voucherDiscount = 0.0;
    if (shopVoucherApplied) {
      voucherDiscount += merchandiseBase * shopVoucherRate;
    }
    voucherDiscount += cartVoucherDiscount;
    if (cashbackVoucher) {
      voucherDiscount += merchandiseBase * cashbackRate;
    }
    if (discountVoucher) {
      voucherDiscount += merchandiseBase * discountVoucherRate;
    }

    var beforeInterest = merchandiseSubtotal +
        shippingSubtotal -
        shippingDiscountSubtotal -
        voucherDiscount -
        coinsDiscount;

    if (beforeInterest < 0) beforeInterest = 0;

    var payLaterInterest = 0.0;
    var totalPayment = beforeInterest;
    if (payLater && payLaterMonths != null) {
      final rate = payLaterInterestRate(payLaterMonths);
      payLaterInterest = beforeInterest * rate;
      totalPayment = beforeInterest + payLaterInterest;
    }

    return CheckoutBreakdown(
      merchandiseSubtotal: merchandiseSubtotal,
      shippingSubtotal: shippingSubtotal,
      shippingDiscountSubtotal: shippingDiscountSubtotal,
      voucherDiscount: voucherDiscount,
      coinsDiscount: coinsDiscount,
      payLaterInterest: payLaterInterest,
      totalPayment: totalPayment,
    );
  }
}

class CheckoutBreakdown {
  const CheckoutBreakdown({
    required this.merchandiseSubtotal,
    required this.shippingSubtotal,
    required this.shippingDiscountSubtotal,
    required this.voucherDiscount,
    required this.coinsDiscount,
    required this.payLaterInterest,
    required this.totalPayment,
  });

  final double merchandiseSubtotal;
  final double shippingSubtotal;
  final double shippingDiscountSubtotal;
  final double voucherDiscount;
  final double coinsDiscount;
  final double payLaterInterest;
  final double totalPayment;
}
