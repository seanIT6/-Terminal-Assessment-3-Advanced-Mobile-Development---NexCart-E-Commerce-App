import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/orders_provider.dart';
import '../utils/currency_format.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = AppCurrency.formatter;

    return Consumer<OrdersProvider>(
      builder: (context, orders, _) {
        if (orders.isLoading && orders.orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (orders.error != null && orders.orders.isEmpty) {
          return Center(child: Text(orders.error!));
        }

        if (orders.orders.isEmpty) {
          return const Center(child: Text('No orders yet. Checkout from cart.'));
        }

        return RefreshIndicator(
          onRefresh: orders.loadOrders,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.orders.length,
            itemBuilder: (context, i) {
              final order = orders.orders[i];
              final date = DateFormat('MMM d, yyyy h:mm a').format(
                DateTime.fromMillisecondsSinceEpoch(order.createdAt),
              );
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('Order #${order.id ?? '-'}'),
                  subtitle: Text(
                    '${order.itemCount} item(s) - ${order.paymentMethod}\n$date',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currency.format(order.total)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: order.id == null
                            ? null
                            : () => orders.deleteOrder(order.id!),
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
}
