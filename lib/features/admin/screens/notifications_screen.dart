import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/notification_model.dart';
// ignore: unused_import
import '../models/order_model.dart';

import '../data/notifications_mock_data.dart';
import '../data/books_mock_data.dart';
import '../data/orders_mock_data.dart';
import '../data/admin_settings_data.dart';

import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/notifications/notification_card.dart';
import '../widgets/books/book_details_dialog.dart';
import '../widgets/orders/order_details_dialog.dart';
import '../widgets/orders/update_status_dialog.dart';

enum NotificationFilter {
  all,
  unread,
  orders,
  inventory,
}

class NotificationsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const NotificationsScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  // Translate notifications interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Shared notifications source
  final _notificationData = NotificationsMockData.instance;

  // Selected notification filter
  NotificationFilter _selectedFilter =
      NotificationFilter.all;

  // Filter notification records
  List<NotificationModel> get _filteredNotifications {
    final notifications = _notificationData.notifications;

    switch (_selectedFilter) {
      case NotificationFilter.all:
        return notifications;

      case NotificationFilter.unread:
        return notifications.where(
          (notification) => !notification.isRead,
        ).toList();

      case NotificationFilter.orders:
        return notifications.where(
          (notification) =>
              notification.type == NotificationType.newOrder,
        ).toList();

      case NotificationFilter.inventory:
        return notifications.where(
          (notification) =>
              notification.type.isInventoryAlert,
        ).toList();
    }
  }

  // Open notification target
  Future<void> _openNotification(
    NotificationModel notification,
  ) async {
    switch (notification.type) {
      case NotificationType.newOrder:
        await _openRelatedOrder(notification);
        break;

      case NotificationType.lowStock:
      case NotificationType.outOfStock:
        await _openRelatedBook(notification);
        break;
    }
  }

  // Open related borrowing order
  Future<void> _openRelatedOrder(
    NotificationModel notification,
  ) async {
    final order = OrdersMockData.getOrderById(
      notification.relatedId,
    );

    if (order == null) {
      _showMessage(
        _t(
          'The related order is no longer available.',
          'الطلب المرتبط بالإشعار لم يعد متاحاً.',
        ),

        isError: true,
      );

      return;
    }

    // Mark notification as read
    _notificationData.setReadStatus(
      notification.id,
      true,
    );

    // Open existing order details dialog
    final result = await showDialog<StatusUpdateResult>(
      context: context,

      builder: (context) {
        return OrderDetailsDialog(order: order);
      },
    );

    if (!mounted || result == null) {
      return;
    }

    final currentOrder =
        OrdersMockData.getOrderById(order.id);

    if (currentOrder == null) {
      _showMessage(
        _t(
          'Order not found.',
          'الطلب غير موجود.',
        ),

        isError: true,
      );

      return;
    }

    // Prevent duplicate status updates
    if (currentOrder.status == result.status) {
      return;
    }

    // Validate backward status correction
    final isRollback =
        result.status.index < currentOrder.status.index;

    if (isRollback &&
        (result.reason == null ||
            result.reason!.trim().isEmpty)) {
      _showMessage(
        _t(
          'A correction reason is required.',
          'يجب إدخال سبب تصحيح حالة الطلب.',
        ),

        isError: true,
      );

      return;
    }

    // Update shared order data
    final updated = OrdersMockData.updateOrderStatus(
      order.id,
      result.status,
    );

    if (!updated) {
      _showMessage(
        _t(
          'Unable to update order status.',
          'تعذر تحديث حالة الطلب.',
        ),

        isError: true,
      );

      return;
    }

    // Refresh notifications
    _notificationData.synchronize();

    // Localized order status
    final statusLabel =
        StatusBadge.orderLabel(result.status);

    _showMessage(
      _t(
        '${order.orderNumber} updated to $statusLabel.',

        'تم تحديث حالة الطلب '
        '${order.orderNumber} إلى $statusLabel.',
      ),
    );
  }

  // Open related book
  Future<void> _openRelatedBook(
    NotificationModel notification,
  ) async {
    final matchingBooks = BooksMockData.books.where(
      (book) => book.id == notification.relatedId,
    );

    if (matchingBooks.isEmpty) {
      _notificationData.synchronize();

      _showMessage(
        _t(
          'The related book is no longer available.',
          'الكتاب المرتبط بالإشعار لم يعد متاحاً.',
        ),

        isError: true,
      );

      return;
    }

    final book = matchingBooks.first;

    // Mark notification as read
    _notificationData.setReadStatus(
      notification.id,
      true,
    );

    // Open existing book details dialog
    await showDialog<void>(
      context: context,

      builder: (context) {
        return BookDetailsDialog(book: book);
      },
    );
  }

  // Display feedback message
  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),

        backgroundColor: isError
            ? AdminTheme.error
            : AdminTheme.primary,

        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Select notification filter
  void _selectFilter(NotificationFilter filter) {
    setState(() {
      _selectedFilter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _notificationData,

      builder: (context, child) {
        final notifications = _filteredNotifications;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Back to overview
              TextButton.icon(
                onPressed: widget.onBack,

                icon: const Icon(
                  Icons.arrow_back_rounded,
                ),

                label: Text(
                  _t(
                    'Back to Overview',
                    'العودة إلى النظرة العامة',
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Page header
              _buildHeader(),

              const SizedBox(height: 32),

              // Notification statistics
              _buildStatistics(),

              const SizedBox(height: 32),

              // Notification records
              _buildNotificationsPanel(notifications),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // Notifications page header
  Widget _buildHeader() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,

      crossAxisAlignment: WrapCrossAlignment.center,

      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              _t(
                'Notifications',
                'الإشعارات',
              ),

              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AdminTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _t(
                'Stay updated with your library activity.',
                'تابع آخر المستجدات والأنشطة في مكتبتك.',
              ),

              style: const TextStyle(
                fontSize: 14,
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        ),

        // Refresh notifications
        OutlinedButton.icon(
          onPressed: _notificationData.synchronize,

          icon: const Icon(
            Icons.refresh_rounded,
            size: 20,
          ),

          label: Text(
            _t('Refresh', 'تحديث'),
          ),
        ),
      ],
    );
  }

  // Responsive notification statistics
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;

        final columns =
            constraints.maxWidth >= 750 ? 3 : 1;

        final cardWidth =
            (constraints.maxWidth -
                spacing * (columns - 1)) /
            columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: [
            // Total notifications
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Total Notifications',
                  'إجمالي الإشعارات',
                ),

                value:
                    _notificationData.totalCount.toString(),

                subtitle: _t(
                  'All notification records',
                  'جميع سجلات الإشعارات',
                ),

                icon: Icons.notifications_outlined,
                color: AdminTheme.primary,

                onTap: () {
                  _selectFilter(NotificationFilter.all);
                },
              ),
            ),

            // Unread notifications
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Unread',
                  'غير مقروءة',
                ),

                value:
                    _notificationData.unreadCount.toString(),

                subtitle: _t(
                  'Pending notifications',
                  'الإشعارات التي لم تتم قراءتها',
                ),

                icon: Icons.mark_email_unread_outlined,
                color: AdminTheme.info,

                onTap: () {
                  _selectFilter(NotificationFilter.unread);
                },
              ),
            ),

            // Inventory alerts
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Inventory Alerts',
                  'تنبيهات المخزون',
                ),

                value: _notificationData
                    .inventoryAlertsCount.toString(),

                subtitle: _t(
                  'Stock-related warnings',
                  'التنبيهات المتعلقة بمخزون الكتب',
                ),

                icon: Icons.warning_amber_rounded,
                color: AdminTheme.warning,

                onTap: () {
                  _selectFilter(
                    NotificationFilter.inventory,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // Notification records panel
  Widget _buildNotificationsPanel(
    List<NotificationModel> notifications,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(12),

        border: Border.all(
          color: AdminTheme.border,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Panel header
          Wrap(
            spacing: 16,
            runSpacing: 12,

            crossAxisAlignment:
                WrapCrossAlignment.center,

            children: [
              Text(
                _t(
                  'All Notifications',
                  'جميع الإشعارات',
                ),

                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),

              // Mark all notifications as read
              TextButton.icon(
                onPressed:
                    _notificationData.unreadCount == 0
                        ? null
                        : _notificationData.markAllAsRead,

                icon: const Icon(
                  Icons.done_all_rounded,
                  size: 20,
                ),

                label: Text(
                  _t(
                    'Mark All as Read',
                    'تحديد الكل كمقروء',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Notification filters
          Wrap(
            spacing: 10,
            runSpacing: 10,

            children: [
              _buildFilterChip(
                filter: NotificationFilter.all,

                label: _t(
                  'All',
                  'الكل',
                ),
              ),

              _buildFilterChip(
                filter: NotificationFilter.unread,

                label: _t(
                  'Unread',
                  'غير مقروءة',
                ),
              ),

              _buildFilterChip(
                filter: NotificationFilter.orders,

                label: _t(
                  'Orders',
                  'الطلبات',
                ),
              ),

              _buildFilterChip(
                filter: NotificationFilter.inventory,

                label: _t(
                  'Inventory',
                  'المخزون',
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Notification list
          if (notifications.isEmpty)
            _buildEmptyState()
          else
            for (final notification in notifications)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 12,
                ),

                child: NotificationCard(
                  key: ValueKey(notification.id),

                  notification: notification,

                  // Open related book or order
                  onOpen: () {
                    _openNotification(notification);
                  },

                  // Toggle read status
                  onReadStatusChanged: () {
                    _notificationData.setReadStatus(
                      notification.id,
                      !notification.isRead,
                    );
                  },
                ),
              ),

          const SizedBox(height: 8),

          // Notification list footer
          Text(
            _t(
              'Showing ${notifications.length} notifications',
              'عدد الإشعارات المعروضة: ${notifications.length}',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Reusable filter chip
  Widget _buildFilterChip({
    required NotificationFilter filter,
    required String label,
  }) {
    final isSelected = _selectedFilter == filter;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,

      selectedColor:
          AdminTheme.primary.withValues(alpha: 0.12),

      backgroundColor: AdminTheme.background,

      labelStyle: TextStyle(
        color: isSelected
            ? AdminTheme.primary
            : AdminTheme.textSecondary,

        fontWeight: isSelected
            ? FontWeight.w600
            : FontWeight.normal,
      ),

      side: BorderSide(
        color: isSelected
            ? AdminTheme.primary
            : AdminTheme.border,
      ),

      onSelected: (_) {
        _selectFilter(filter);
      },
    );
  }

  // Empty notifications state
  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,

      child: Padding(
        padding: const EdgeInsets.all(40),

        child: Column(
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 52,
              color: AdminTheme.textSecondary,
            ),

            const SizedBox(height: 16),

            Text(
              _t(
                'No Notifications',
                'لا توجد إشعارات',
              ),

              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AdminTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _t(
                'There are no notifications matching '
                'the selected filter.',

                'لا توجد إشعارات مطابقة للفلتر المحدد.',
              ),

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}