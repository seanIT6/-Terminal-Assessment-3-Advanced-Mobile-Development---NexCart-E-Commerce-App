import 'package:flutter/material.dart';

import '../utils/checkout_math.dart';
import '../utils/currency_format.dart';

class PaymentSummary extends StatelessWidget {
  const PaymentSummary({
    super.key,
    required this.breakdown,
    this.showPayLaterInterest = false,
  });

  final CheckoutBreakdown breakdown;
  final bool showPayLaterInterest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        _line(context, 'Merchandise Subtotal', breakdown.merchandiseSubtotal),
        _line(context, 'Shipping Subtotal', breakdown.shippingSubtotal),
        _line(
          context,
          'Shipping Discount Subtotal',
          breakdown.shippingDiscountSubtotal > 0
              ? -breakdown.shippingDiscountSubtotal
              : 0,
          valueColor: breakdown.shippingDiscountSubtotal > 0
              ? scheme.primary
              : null,
        ),
        _line(
          context,
          'Voucher Discount',
          breakdown.voucherDiscount > 0 ? -breakdown.voucherDiscount : 0,
          valueColor: breakdown.voucherDiscount > 0 ? scheme.primary : null,
        ),
        _line(
          context,
          'NexCart Coins',
          breakdown.coinsDiscount > 0 ? -breakdown.coinsDiscount : 0,
          valueColor: breakdown.coinsDiscount > 0 ? scheme.primary : null,
        ),
        if (showPayLaterInterest && breakdown.payLaterInterest > 0)
          _line(context, 'PayLater Interest', breakdown.payLaterInterest),
        const Divider(height: 24),
        _line(
          context,
          'Total Payment',
          breakdown.totalPayment,
          isTotal: true,
        ),
      ],
    );
  }

  Widget _line(
    BuildContext context,
    String label,
    double amount, {
    Color? valueColor,
    bool isTotal = false,
  }) {
    final style = isTotal
        ? Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor ?? Theme.of(context).colorScheme.primary,
            )
        : Theme.of(context).textTheme.bodyLarge;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTotal ? 4 : 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? style
                  : Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
            ),
          ),
          Text(
            AppCurrency.format(amount),
            style: style?.copyWith(
              color: valueColor ??
                  (amount < 0
                      ? Theme.of(context).colorScheme.primary
                      : null),
            ),
          ),
        ],
      ),
    );
  }
}
