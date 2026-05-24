import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_format.dart';
import '../utils/product_display.dart';
import '../utils/responsive.dart';
import 'cart_screen.dart';
import 'store_chat_list_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogProvider>().loadProducts();
    });
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  void _openChat() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const StoreChatListScreen()),
    );
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  Future<void> _showFilters(BuildContext context) async {
    final catalog = context.read<CatalogProvider>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Sort & filter', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 8),
                ListTile(
                  title: const Text('Default'),
                  onTap: () {
                    catalog.setSort(ProductSort.none);
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  title: const Text('Price: Low to High'),
                  onTap: () {
                    catalog.setSort(ProductSort.priceLow);
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  title: const Text('Price: High to Low'),
                  onTap: () {
                    catalog.setSort(ProductSort.priceHigh);
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  title: const Text('Top rated'),
                  onTap: () {
                    catalog.setSort(ProductSort.rating);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final currency = AppCurrency.formatter;

    return Consumer2<CatalogProvider, CartProvider>(
      builder: (context, catalog, cart, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                Responsive.pagePadding(width).left,
                4,
                Responsive.pagePadding(width).right,
                8,
              ),
              child: _PromoBanner(),
            ),
            Padding(
              padding: Responsive.pagePadding(width).copyWith(top: 8, bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      readOnly: true,
                      onTap: _openSearch,
                      decoration: InputDecoration(
                        hintText: catalog.searchQuery.isEmpty
                            ? 'Search products...'
                            : catalog.searchQuery,
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Badge(
                    isLabelVisible: cart.itemCount > 0,
                    label: Text('${cart.itemCount}'),
                    child: IconButton.filledTonal(
                      onPressed: _openCart,
                      icon: const Icon(Icons.shopping_cart_outlined),
                      tooltip: 'Cart',
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: _openChat,
                    icon: const Icon(Icons.chat_bubble_outline),
                    tooltip: 'Chat',
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding(width).left),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showFilters(context),
                    icon: const Icon(Icons.tune, size: 18),
                    label: const Text('Filters'),
                  ),
                  Text(
                    '${catalog.displayedProducts.length} items',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.pagePadding(width).left,
                ),
                itemCount: catalog.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final cat = catalog.categories[i];
                  return FilterChip(
                    label: Text(cat, overflow: TextOverflow.ellipsis),
                    selected: cat == catalog.selectedCategory,
                    onSelected: (_) => catalog.setCategory(cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _buildBody(context, catalog, currency, width),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CatalogProvider catalog,
    NumberFormat currency,
    double width,
  ) {
    if (catalog.isLoading && catalog.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (catalog.error != null && catalog.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(catalog.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: catalog.loadProducts,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final items = catalog.displayedProducts;
    if (items.isEmpty) {
      return const Center(child: Text('No products match your search.'));
    }

    final columns = Responsive.gridColumns(width);
    final padding = Responsive.pagePadding(width);

    return RefreshIndicator(
      onRefresh: catalog.loadProducts,
      child: GridView.builder(
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: _gridExtent(width),
        ),
        itemCount: items.length,
        itemBuilder: (context, i) => _ProductCard(
          product: items[i],
          currency: currency,
          onTap: () => _openProduct(items[i]),
        ),
      ),
    );
  }

  double _gridExtent(double width) {
    if (width < 360) return 220;
    if (width < 600) return 228;
    return 236;
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.currency,
    required this.onTap,
  });

  final Product product;
  final NumberFormat currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sold = ProductDisplay.soldLabel(product);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    color: scheme.surfaceContainerHighest,
                    padding: const EdgeInsets.all(10),
                    width: double.infinity,
                    child: Image.network(
                      product.image,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_not_supported),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 12, color: scheme.onSecondaryContainer),
                          const SizedBox(width: 3),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        sold,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currency.format(product.price),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient(context),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NexCart Deals',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap a product for full details & reviews',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
              ],
            ),
          ),
          const Icon(Icons.local_mall_rounded, color: Colors.white70, size: 44),
        ],
      ),
    );
  }
}
