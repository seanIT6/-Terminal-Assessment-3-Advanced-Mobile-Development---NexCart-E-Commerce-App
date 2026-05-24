import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/catalog_provider.dart';
import '../utils/currency_format.dart';
import '../utils/product_display.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryCtrl = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Product> _results(CatalogProvider catalog) {
    final q = _queryCtrl.text.trim();
    if (q.isEmpty) {
      return catalog.products.take(12).toList();
    }
    return catalog.searchSuggestions(q, limit: 20);
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  void _applySearch(CatalogProvider catalog) {
    catalog.setSearch(_queryCtrl.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _queryCtrl,
          focusNode: _focus,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search products...',
            border: InputBorder.none,
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _applySearch(context.read<CatalogProvider>()),
        ),
        actions: [
          if (_queryCtrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _queryCtrl.clear();
                setState(() {});
              },
            ),
        ],
      ),
      body: Consumer<CatalogProvider>(
        builder: (context, catalog, _) {
          if (catalog.isLoading && catalog.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final results = _results(catalog);
          final isEmptyQuery = _queryCtrl.text.trim().isEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  isEmptyQuery ? 'Popular searches' : 'Search suggestions',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Text(
                          isEmptyQuery
                              ? 'No products loaded yet.'
                              : 'No products match your search.',
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final product = results[i];
                          return Card(
                            child: ListTile(
                              leading: SizedBox(
                                width: 48,
                                height: 48,
                                child: Image.network(
                                  product.image,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.shopping_bag_outlined),
                                ),
                              ),
                              title: Text(
                                product.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${AppCurrency.format(product.price)} · ${ProductDisplay.soldLabel(product)}',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _openProduct(product),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
