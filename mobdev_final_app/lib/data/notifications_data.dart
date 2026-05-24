import '../models/notification_item.dart';

class NotificationsData {
  NotificationsData._();

  static List<NotificationItem> seed() {
    final now = DateTime.now();
    return [
      NotificationItem(
        id: 'o1',
        kind: NotificationKind.orderUpdate,
        title: 'Parcel has been delivered',
        body: 'Your order #1042 was delivered today. Tap to rate your purchase.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      NotificationItem(
        id: 'o2',
        kind: NotificationKind.orderUpdate,
        title: 'Order completed',
        body: 'Thank you for shopping! Order #1038 is marked as completed.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationItem(
        id: 'o3',
        kind: NotificationKind.orderUpdate,
        title: 'Out for delivery',
        body: 'Rider is on the way with your package. Estimated arrival: today.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      NotificationItem(
        id: 'p1',
        kind: NotificationKind.promotion,
        title: 'Flash sale — up to 50% off',
        body: 'Selected electronics are on sale until midnight. Shop now!',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      NotificationItem(
        id: 'p2',
        kind: NotificationKind.promotion,
        title: 'Free shipping event',
        body: 'Spend ₱499+ on fashion items and get free shipping this weekend.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationItem(
        id: 'p3',
        kind: NotificationKind.promotion,
        title: 'New user voucher',
        body: 'Use code WELCOME10 for 10% off your first checkout.',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}
