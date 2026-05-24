import '../models/product.dart';

class ProductDisplay {
  ProductDisplay._();

  /// Display sold count (uses API rating count when available).
  static int soldCount(Product product) {
    if (product.ratingCount > 0) return product.ratingCount;
    return 120 + (product.id * 89) % 9900;
  }

  static String soldLabel(Product product) {
    final n = soldCount(product);
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}k sold';
    }
    return '$n sold';
  }
}
