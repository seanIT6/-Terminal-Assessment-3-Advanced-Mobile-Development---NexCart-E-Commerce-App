import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

enum ProductSort { none, priceLow, priceHigh, rating }

class CatalogProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _loading = false;
  String? _error;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  ProductSort _sort = ProductSort.none;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _loading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  ProductSort get sort => _sort;

  List<String> get categories {
    final set = _products.map((e) => e.category).toSet().toList()..sort();
    return ['All', ...set];
  }

  List<Product> get displayedProducts {
    var list = List<Product>.from(_products);

    if (_selectedCategory != 'All') {
      list = list.where((p) => p.category == _selectedCategory).toList();
    }

    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (p) =>
                p.title.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q),
          )
          .toList();
    }

    switch (_sort) {
      case ProductSort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case ProductSort.none:
        break;
    }

    return list;
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Product title suggestions while typing (does not affect grid until applied).
  List<Product> searchSuggestions(String query, {int limit = 8}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    return _products
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q),
        )
        .take(limit)
        .toList();
  }

  void setSort(ProductSort sort) {
    _sort = sort;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _products = await ProductService.instance.fetchProducts();
      if (!categories.contains(_selectedCategory)) {
        _selectedCategory = 'All';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
