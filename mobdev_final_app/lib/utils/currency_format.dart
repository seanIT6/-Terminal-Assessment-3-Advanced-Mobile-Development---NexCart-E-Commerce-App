import 'package:intl/intl.dart';

export 'package:intl/intl.dart' show NumberFormat;

/// Philippine peso (₱) formatting for prices and totals.
class AppCurrency {
  AppCurrency._();

  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 2,
  );

  static NumberFormat get formatter => _formatter;

  static String format(double amount) => _formatter.format(amount);
}
