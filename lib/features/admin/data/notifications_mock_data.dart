import 'package:flutter/foundation.dart';

import '../models/notification_model.dart';
import '../models/order_model.dart';

import 'books_mock_data.dart';
import 'orders_mock_data.dart';
import 'admin_settings_data.dart';

class NotificationsMockData extends ChangeNotifier {
  // Shared notifications instance
  static final NotificationsMockData instance =
      NotificationsMockData._();

  NotificationsMockData._() {
    // Refresh notifications when settings change
    AdminSettingsData.instance.addListener(
      synchronize,
    );
  }

  // Read current application settings
  final _settingsData = AdminSettingsData.instance;

  // Dynamic low stock threshold
  static int get lowStockThreshold {
    return AdminSettingsData
        .instance.settings.lowStockThreshold;
  }

  // Local notification records
  final Map<String, NotificationModel> _notifications = {};

  // Return visible notifications sorted by date
  List<NotificationModel> get notifications {
    final settings = _settingsData.settings;

    final result = _notifications.values.where(
      (notification) {
        switch (notification.type) {
          case NotificationType.newOrder:
            return settings.newOrderNotifications;

          case NotificationType.lowStock:
            return settings.lowStockNotifications;

          case NotificationType.outOfStock:
            return settings.outOfStockNotifications;
        }
      },
    ).toList();

    result.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return List.unmodifiable(result);
  }

  // Total visible notifications
  int get totalCount => notifications.length;

  // Unread visible notifications
  int get unreadCount {
    return notifications.where(
      (notification) => !notification.isRead,
    ).length;
  }

  // Visible inventory alerts
  int get inventoryAlertsCount {
    return notifications.where(
      (notification) =>
          notification.type.isInventoryAlert,
    ).length;
  }

  // Generate notifications from shared mock data
  void synchronize() {
    // Generate order notifications
    for (final order in OrdersMockData.orders) {
      final id = 'order-${order.id}';

      final existing = _notifications[id];

      // Keep existing notifications after status changes
      if (existing != null &&
          existing.arabicTitle != null &&
          existing.arabicMessage != null) {
        continue;
      }

      if (existing == null &&
          order.status != OrderStatus.preparing) {
        continue;
      }

      _notifications[id] = NotificationModel(
        id: id,

        title: existing?.title ??
            'New Borrowing Request',

        message: existing?.message ??
            '${order.borrowerName} submitted '
            'order ${order.orderNumber}.',

        arabicTitle: 'طلب استعارة جديد',

        arabicMessage:
            'قام ${order.borrowerName} بتقديم '
            'طلب الاستعارة ${order.orderNumber}.',

        type: NotificationType.newOrder,
        createdAt: existing?.createdAt ?? order.createdAt,
        relatedId: order.id,
        isRead: existing?.isRead ?? false,
      );
    }

    // Track current inventory alerts
    final activeInventoryIds = <String>{};

    for (final book in BooksMockData.books) {
      NotificationType? type;

      // Out-of-stock condition
      if (book.stockQuantity == 0) {
        type = NotificationType.outOfStock;

      // Low stock condition
      } else if (
          book.stockQuantity > 0 &&
          book.stockQuantity <= lowStockThreshold) {
        type = NotificationType.lowStock;
      }

      // Ignore books with sufficient stock
      if (type == null) {
        continue;
      }

      final id = 'inventory-${book.id}-${type.name}';

      activeInventoryIds.add(id);

      final existing = _notifications[id];

      final isOutOfStock =
          type == NotificationType.outOfStock;

      // English notification title
      final title = isOutOfStock
          ? 'Book Out of Stock'
          : 'Low Stock Warning';

      // Arabic notification title
      final arabicTitle = isOutOfStock
          ? 'نفاد مخزون كتاب'
          : 'تنبيه انخفاض المخزون';

      // English notification message
      final message = isOutOfStock
          ? '${book.title} has no available copies.'
          : '${book.title} has only '
              '${book.stockQuantity} copies remaining.';

      // Arabic notification message
      final arabicMessage = isOutOfStock
          ? 'لا توجد نسخ متاحة من الكتاب '
              '"${book.title}".'
          : 'عدد النسخ المتبقية من الكتاب '
              '"${book.title}": ${book.stockQuantity} فقط.';

      // Preserve unchanged notification records
      if (existing != null &&
          existing.title == title &&
          existing.message == message &&
          existing.arabicTitle == arabicTitle &&
          existing.arabicMessage == arabicMessage) {
        continue;
      }

      _notifications[id] = NotificationModel(
        id: id,
        title: title,
        message: message,
        arabicTitle: arabicTitle,
        arabicMessage: arabicMessage,
        type: type,
        createdAt: existing?.createdAt ?? DateTime.now(),
        relatedId: book.id,
        isRead: existing?.isRead ?? false,
      );
    }

    // Remove resolved inventory alerts
    final resolvedIds = _notifications.entries
        .where(
          (entry) =>
              entry.value.type.isInventoryAlert &&
              !activeInventoryIds.contains(entry.key),
        )
        .map((entry) => entry.key)
        .toList();

    for (final id in resolvedIds) {
      _notifications.remove(id);
    }

    // Refresh notification list and header badge
    notifyListeners();
  }

  // Mark a notification as read or unread
  void setReadStatus(
    String id,
    bool isRead,
  ) {
    final notification = _notifications[id];

    if (notification == null ||
        notification.isRead == isRead) {
      return;
    }

    _notifications[id] = notification.copyWith(
      isRead: isRead,
    );

    notifyListeners();
  }

  // Mark all visible notifications as read
  void markAllAsRead() {
    if (unreadCount == 0) {
      return;
    }

    final visibleIds = notifications
        .map((notification) => notification.id)
        .toSet();

    _notifications.updateAll(
      (id, notification) {
        if (!visibleIds.contains(id)) {
          return notification;
        }

        return notification.copyWith(
          isRead: true,
        );
      },
    );

    notifyListeners();
  }

  @override
  void dispose() {
    _settingsData.removeListener(synchronize);
    super.dispose();
  }
}