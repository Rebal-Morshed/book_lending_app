import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/notification_model.dart';
import '../../data/admin_settings_data.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onReadStatusChanged;
  final VoidCallback onOpen;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onReadStatusChanged,
    required this.onOpen,
  });

  // Translate notification interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Notification icon
  IconData get _icon {
    switch (notification.type) {
      case NotificationType.newOrder:
        return Icons.receipt_long_outlined;

      case NotificationType.lowStock:
        return Icons.warning_amber_rounded;

      case NotificationType.outOfStock:
        return Icons.inventory_2_outlined;
    }
  }

  // Notification color
  Color get _color {
    switch (notification.type) {
      case NotificationType.newOrder:
        return AdminTheme.info;

      case NotificationType.lowStock:
        return AdminTheme.warning;

      case NotificationType.outOfStock:
        return AdminTheme.error;
    }
  }

  // Related item action label
  String get _actionLabel {
    return notification.type == NotificationType.newOrder
        ? _t('View Order', 'عرض الطلب')
        : _t('View Book', 'عرض الكتاب');
  }

  // Format notification date
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} - $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: notification.isRead
          ? AdminTheme.surface
          : AdminTheme.primary.withValues(alpha: 0.05),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: notification.isRead
              ? AdminTheme.border
              : AdminTheme.primary.withValues(alpha: 0.20),
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onOpen,
        hoverColor: AdminTheme.primary.withValues(alpha: 0.04),

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Notification icon
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),

                child: Icon(
                  _icon,
                  color: _color,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              // Notification information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.localizedTitle,

                            style: TextStyle(
                              fontSize: 15,

                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,

                              color: AdminTheme.textPrimary,
                            ),
                          ),
                        ),

                        // Unread indicator
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,

                            decoration: const BoxDecoration(
                              color: AdminTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Localized notification message
                    Text(
                      notification.localizedMessage,

                      style: const TextStyle(
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 12,
                      runSpacing: 8,

                      crossAxisAlignment:
                          WrapCrossAlignment.center,

                      children: [
                        // Notification type
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            color: _color.withValues(
                              alpha: 0.10,
                            ),
                            borderRadius:
                                BorderRadius.circular(6),
                          ),

                          child: Text(
                            notification.type.localizedLabel,

                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _color,
                            ),
                          ),
                        ),

                        // Notification creation date
                        Text(
                          _formatDate(notification.createdAt),
                          textDirection: TextDirection.ltr,

                          style: const TextStyle(
                            fontSize: 11,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Open related book or order
                    Wrap(
                      spacing: 6,

                      crossAxisAlignment:
                          WrapCrossAlignment.center,

                      children: [
                        Text(
                          _actionLabel,

                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.primary,
                          ),
                        ),

                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AdminTheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Mark as read or unread
              IconButton(
                tooltip: notification.isRead
                    ? _t(
                        'Mark as unread',
                        'تحديد كغير مقروء',
                      )
                    : _t(
                        'Mark as read',
                        'تحديد كمقروء',
                      ),

                onPressed: onReadStatusChanged,

                icon: Icon(
                  notification.isRead
                      ? Icons.mark_email_unread_outlined
                      : Icons.mark_email_read_outlined,

                  color: AdminTheme.primary,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}