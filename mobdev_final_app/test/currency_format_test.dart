import 'package:flutter_test/flutter_test.dart';
import 'package:mobdev_final_app/utils/currency_format.dart';

void main() {
  test('AppCurrency uses Philippine peso symbol', () {
    expect(AppCurrency.format(1234.5), contains('₱'));
    expect(AppCurrency.format(1234.5), isNot(contains('\$')));
  });
}
