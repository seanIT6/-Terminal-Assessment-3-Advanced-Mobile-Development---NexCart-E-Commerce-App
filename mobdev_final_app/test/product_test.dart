import 'package:flutter_test/flutter_test.dart';
import 'package:mobdev_final_app/models/product.dart';

void main() {
  test('Product.fromJson parses FakeStore fields', () {
    final p = Product.fromJson({
      'id': 1,
      'title': 'Bag',
      'price': 99.5,
      'description': 'desc',
      'category': 'fashion',
      'image': 'https://img',
      'rating': {'rate': 4.2, 'count': 10},
    });

    expect(p.id, 1);
    expect(p.title, 'Bag');
    expect(p.price, 99.5);
    expect(p.rating, 4.2);
    expect(p.ratingCount, 10);
  });
}
