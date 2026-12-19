import '../data/admin_settings_data.dart';

enum NotificationType {
  newOrder,
  lowStock,
  outOfStock,
}

// Notification type display labels
extension NotificationTypeExtension on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.newOrder:
        return 'New Order';

      case NotificationType.lowStock:
        return 'Low Stock';

      case NotificationType.outOfStock:
        return 'Out of Stock';
    }
  }

  // Localized notification type label
  String get localizedLabel {
    final settings = AdminSettingsData.instance;

    switch (this) {
      case NotificationType.newOrder:
        return settings.translate(
          label,
          'طلب جديد',
        );

      case NotificationType.lowStock:
        return settings.translate(
          label,
          'مخزون منخفض',
        );

      case NotificationType.outOfStock:
        return settings.translate(
          label,
          'نافد المخزون',
        );
    }
  }

  // Check if notification is inventory related
  bool get isInventoryAlert {
    return this == NotificationType.lowStock ||
        this == NotificationType.outOfStock;
  }
}

class NotificationModel {
  final String id;

  // Original English content
  final String title;
  final String message;

  // Optional Arabic content
  final String? arabicTitle;
  final String? arabicMessage;

  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;

  // Related book or order identifier
  final int relatedId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.relatedId,
    this.arabicTitle,
    this.arabicMessage,
    this.isRead = false,
  });

  // Display title in the selected language
  String get localizedTitle {
    return AdminSettingsData.instance.translate(
      title,
      arabicTitle ?? title,
    );
  }

  // Display message in the selected language
  String get localizedMessage {
    return AdminSettingsData.instance.translate(
      message,
      arabicMessage ?? message,
    );
  }

  // Create an updated notification
  NotificationModel copyWith({
    bool? isRead,
  }) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      arabicTitle: arabicTitle,
      arabicMessage: arabicMessage,
      type: type,
      createdAt: createdAt,
      relatedId: relatedId,
      isRead: isRead ?? this.isRead,
    );
  }
}