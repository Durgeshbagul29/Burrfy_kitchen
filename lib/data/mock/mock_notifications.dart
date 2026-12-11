import '../../features/notifications/models/notification_model.dart';

List<NotificationModel> buildMockNotifications() {
  DateTime ago(int m) => DateTime.now().subtract(Duration(minutes: m));
  NotificationModel n(String id, NotificationType t, String title, String desc,
          int minutes, String ref, {bool read = false}) =>
      NotificationModel(
        id: id,
        type: t,
        title: title,
        description: desc,
        createdAt: ago(minutes),
        referenceId: ref,
        isRead: read,
      );

  return [
    n('N-01', NotificationType.newOrder, 'New Food Order',
        'Rohit Sharma placed order #BK-2841 worth ₹546.', 4, 'BK-2841'),
    n('N-02', NotificationType.newOrder, 'New Food Order',
        'Priya Nair placed a pickup order #BK-2840 for 2 Chicken Biryani.', 9, 'BK-2840'),
    n('N-03', NotificationType.newTiffin, 'New Tiffin Subscription',
        'Ananya Iyer requested a Veg Thali Tiffin – Monthly plan.', 35, 'SUB-1042'),
    n('N-04', NotificationType.paymentReceived, 'Payment Received',
        '₹1,048 received via UPI for order #BK-2839.', 60, 'BK-2839'),
    n('N-05', NotificationType.orderCancelled, 'Order Cancelled',
        'Order #BK-2834 was cancelled.', 175, 'BK-2834', read: true),
    n('N-06', NotificationType.tiffinRenewed, 'Tiffin Subscription Renewed',
        'Vikram Singh renewed the Non-Veg Lunch & Dinner plan for 30 days.', 300, 'SUB-1043'),
    n('N-07', NotificationType.subscriptionPaused, 'Subscription Paused',
        'Kavita Joshi paused her Executive Dinner Tiffin for travel.', 620, 'SUB-1046', read: true),
    n('N-08', NotificationType.newTiffin, 'New Tiffin Subscription',
        'Imran Khan requested a Non-Veg Lunch Tiffin – Weekly plan.', 900, 'SUB-1049'),
    n('N-09', NotificationType.paymentReceived, 'Payment Received',
        '₹3,250 received for subscription SUB-1044.', 1500, 'SUB-1044', read: true),
    n('N-10', NotificationType.newOrder, 'New Food Order',
        'Divya Menon placed order #BK-2836 worth ₹513.', 2200, 'BK-2836', read: true),
  ];
}
