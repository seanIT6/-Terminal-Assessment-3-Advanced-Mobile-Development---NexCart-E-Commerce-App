import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/notifications_data.dart';
import '../models/notification_item.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = NotificationsData.seed();
    final orders = items.where((n) => n.kind == NotificationKind.orderUpdate).toList();
    final promos = items.where((n) => n.kind == NotificationKind.promotion).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionHeader(context, 'Order updates', Icons.local_shipping_outlined),
        const SizedBox(height: 8),
        if (orders.isEmpty)
          const _EmptyHint('No order updates yet.')
        else
          ...orders.map((n) => _NotificationTile(item: n)),
        const SizedBox(height: 24),
        _sectionHeader(context, 'Events & discounts', Icons.celebration_outlined),
        const SizedBox(height: 8),
        if (promos.isEmpty)
          const _EmptyHint('No promotions right now.')
        else
          ...promos.map((n) => _NotificationTile(item: n)),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final isOrder = item.kind == NotificationKind.orderUpdate;
    final icon = isOrder ? Icons.inventory_2_outlined : Icons.local_offer_outlined;
    final color = isOrder
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.tertiary;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(item.body),
            const SizedBox(height: 4),
            Text(
              _timeAgo(item.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d, yyyy').format(dt);
  }
}
