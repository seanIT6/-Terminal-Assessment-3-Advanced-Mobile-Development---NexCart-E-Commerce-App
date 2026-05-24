import 'package:flutter/foundation.dart';

import '../models/cart_line.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, Product> _items = {};
  final Map<int, int> _quantities = {};
  final Set<int> _selected = {};

  List<Product> get items => _items.values.toList(growable: false);

  int quantityOf(int productId) => _quantities[productId] ?? 1;

  /// Total units in cart (sum of quantities).
  int get itemCount =>
      _quantities.values.fold<int>(0, (sum, q) => sum + q);

  int get selectedCount =>
      _selected.fold<int>(0, (sum, id) => sum + quantityOf(id));

  bool contains(int productId) => _items.containsKey(productId);
  bool isSelected(int productId) => _selected.contains(productId);

  List<Product> get selectedItems => _items.values
      .where((p) => _selected.contains(p.id))
      .toList(growable: false);

  List<CartLine> get selectedLines => selectedItems
      .map((p) => CartLine(product: p, quantity: quantityOf(p.id)))
      .toList(growable: false);

  Set<int> get selectedIds => Set.unmodifiable(_selected);

  double get total => _items.entries.fold(
        0.0,
        (sum, e) => sum + e.value.price * quantityOf(e.key),
      );

  double get selectedTotal => selectedLines.fold(
        0.0,
        (sum, line) => sum + line.lineTotal,
      );

  void add(Product product, {int quantity = 1}) {
    final q = quantity.clamp(1, 99);
    if (_items.containsKey(product.id)) {
      _quantities[product.id] = (quantityOf(product.id) + q).clamp(1, 99);
    } else {
      _items[product.id] = product;
      _quantities[product.id] = q;
      _selected.add(product.id);
    }
    notifyListeners();
  }

  void increment(int productId) {
    if (!_items.containsKey(productId)) return;
    final next = quantityOf(productId) + 1;
    if (next > 99) return;
    _quantities[productId] = next;
    notifyListeners();
  }

  void decrement(int productId) {
    if (!_items.containsKey(productId)) return;
    if (quantityOf(productId) <= 1) {
      remove(productId);
      return;
    }
    _quantities[productId] = quantityOf(productId) - 1;
    notifyListeners();
  }

  void setQuantity(int productId, int quantity) {
    if (!_items.containsKey(productId)) return;
    final q = quantity.clamp(1, 99);
    _quantities[productId] = q;
    notifyListeners();
  }

  void remove(int productId) {
    _items.remove(productId);
    _quantities.remove(productId);
    _selected.remove(productId);
    notifyListeners();
  }

  void toggleSelect(int productId) {
    if (!_items.containsKey(productId)) return;
    if (_selected.contains(productId)) {
      _selected.remove(productId);
    } else {
      _selected.add(productId);
    }
    notifyListeners();
  }

  void selectAll() {
    _selected
      ..clear()
      ..addAll(_items.keys);
    notifyListeners();
  }

  void clearSelection() {
    _selected.clear();
    notifyListeners();
  }

  void removeSelectedFromCart() {
    for (final id in _selected.toList()) {
      _items.remove(id);
      _quantities.remove(id);
    }
    _selected.clear();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _quantities.clear();
    _selected.clear();
    notifyListeners();
  }
}
