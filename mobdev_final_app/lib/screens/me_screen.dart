import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/order_record.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/user_profile_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_format.dart';
import '../widgets/my_wallet_section.dart';
import 'cart_screen.dart';
import 'settings_screen.dart';
import 'store_chat_list_screen.dart';

class MeScreen extends StatefulWidget {
  const MeScreen({super.key});

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      context.read<UserProfileProvider>().initFromAuth(
            displayName: auth.displayName,
            email: auth.userEmail,
          );
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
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

  Widget _purchaseTab(BuildContext context, IconData icon, String label) {
    final color = Theme.of(context).colorScheme.primary;
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>();
    final userProfile = context.watch<UserProfileProvider>().profile;
    final cartCount = context.watch<CartProvider>().itemCount;
    final file = profile.imageFile;
    final displayName =
        userProfile.name.isNotEmpty ? userProfile.name : auth.displayName;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
          decoration: BoxDecoration(
            gradient: AppTheme.brandGradient(context),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: _openSettings,
                    icon: const Icon(Icons.settings_outlined, color: Colors.white),
                  ),
                  Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: IconButton(
                      tooltip: 'Cart',
                      onPressed: _openCart,
                      icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Chats',
                    onPressed: _openChat,
                    icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  ),
                ],
              ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage: file != null ? FileImage(file) : null,
                    child: file == null
                        ? const Icon(Icons.person, size: 36, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (auth.userEmail != null)
                          Text(
                            auth.userEmail!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final err = await profile.pickFromGallery();
                      if (!context.mounted || err == null) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err)),
                      );
                    },
                    icon: const Icon(Icons.photo_camera_outlined),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'My Purchases',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                TabBar(
                  controller: _tab,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    _purchaseTab(context, Icons.account_balance_wallet_outlined, 'To Pay'),
                    _purchaseTab(context, Icons.inventory_2_outlined, 'To Ship'),
                    _purchaseTab(context, Icons.local_shipping_outlined, 'To Receive'),
                    _purchaseTab(context, Icons.star_rounded, 'To Rate'),
                  ],
                ),
                SizedBox(
                  height: 300,
                  child: TabBarView(
                    controller: _tab,
                    children: [
                      _PurchaseList(status: OrderRecord.statusToPay),
                      _PurchaseList(status: OrderRecord.statusToShip),
                      _PurchaseList(status: OrderRecord.statusToReceive),
                      _PurchaseList(status: OrderRecord.statusToRate),
                    ],
                  ),
                ),
                const MyWalletSection(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PurchaseList extends StatelessWidget {
  const _PurchaseList({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final currency = AppCurrency.formatter;

    return Consumer<OrdersProvider>(
      builder: (context, orders, _) {
        if (orders.isLoading && orders.orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final list = orders.byStatus(status);
        if (list.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(_emptyMessage(status), textAlign: TextAlign.center),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: orders.loadOrders,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final order = list[i];
              final date = DateFormat('MMM d, yyyy').format(
                DateTime.fromMillisecondsSinceEpoch(order.createdAt),
              );
              final firstTitle = order.itemSummaries.isNotEmpty
                  ? order.itemSummaries.first['title']?.toString() ?? 'Order'
                  : 'Order';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  firstTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '#${order.id} · ${order.itemCount} item(s)',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  '${order.paymentMethod} · $date',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            currency.format(order.total),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      if (order.id != null && status != OrderRecord.statusToRate)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () =>
                                orders.advanceStatus(order.id!, status),
                            child: Text(_actionLabel(status)),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _emptyMessage(String status) {
    switch (status) {
      case OrderRecord.statusToPay:
        return 'No orders waiting for payment.';
      case OrderRecord.statusToShip:
        return 'No orders to ship yet.';
      case OrderRecord.statusToReceive:
        return 'No orders in delivery.';
      case OrderRecord.statusToRate:
        return 'No orders to rate.';
      default:
        return 'No orders.';
    }
  }

  String _actionLabel(String status) {
    switch (status) {
      case OrderRecord.statusToPay:
        return 'Mark paid';
      case OrderRecord.statusToShip:
        return 'Shipped';
      case OrderRecord.statusToReceive:
        return 'Received';
      default:
        return 'Next';
    }
  }
}
