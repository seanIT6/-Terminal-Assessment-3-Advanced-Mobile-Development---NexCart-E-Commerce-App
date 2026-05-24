import '../models/product.dart';
import '../models/product_review.dart';
import '../models/shop_info.dart';

class ProductDetailData {
  ProductDetailData._();

  static ShopInfo shopFor(Product product) {
    final name = _shopName(product.category);
    final seed = product.id;
    return ShopInfo(
      name: name,
      rating: (4.2 + (seed % 8) * 0.1).clamp(4.0, 5.0),
      productCount: 120 + (seed * 17) % 800,
      chatResponsePercent: 85 + (seed % 15),
    );
  }

  static List<ProductReview> reviewsFor(Product product) {
    final samples = [
      (
        'Maria L.',
        5.0,
        'Exactly as described. Fast delivery and great packaging.',
      ),
      (
        'Juan D.',
        4.0,
        'Good quality for the price. Would buy again from this shop.',
      ),
      (
        'Ana R.',
        5.0,
        'Love it! Matches the photos. Seller was very responsive.',
      ),
      (
        'Carlos M.',
        4.5,
        'Solid product. Minor delay but worth the wait.',
      ),
      (
        'Grace T.',
        3.5,
        'Decent item. Size fits well. Shipping took a few extra days.',
      ),
    ];
    final count = 3 + (product.id % 3);
    return List.generate(count, (i) {
      final s = samples[(product.id + i) % samples.length];
      return ProductReview(
        userName: s.$1,
        rating: s.$2,
        comment: s.$3,
        purchasedAt: DateTime.now().subtract(Duration(days: 4 + i * 7)),
      );
    });
  }

  static String _shopName(String category) {
    final c = category.isEmpty ? 'general' : category;
    final words = c.split(RegExp(r'[\s_-]+'));
    final title = words
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    return '$title Official Store';
  }
}
