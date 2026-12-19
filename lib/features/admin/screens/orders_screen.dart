import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/order_model.dart';

import '../data/orders_mock_data.dart';
import '../data/admin_settings_data.dart';

import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';

import '../widgets/orders/orders_table.dart';
import '../widgets/orders/orders_toolbar.dart';
import '../widgets/orders/order_details_dialog.dart';
import '../widgets/orders/update_status_dialog.dart';

class OrdersScreen extends StatefulWidget {
  final VoidCallback onBack;

  const OrdersScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<OrdersScreen> createState() =>
      _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // Translate orders interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Shared local borrowing orders
  final List<OrderModel> _orders =
      OrdersMockData.orders;

  // Search and filter state
  String _searchQuery = '';
  OrderStatus? _selectedStatus;
  PaymentStatus? _selectedPaymentStatus;

  int _toolbarVersion = 0;

  // Total orders
  int get _totalOrders => _orders.length;

  // Preparing orders
  int get _preparingOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.preparing,
    ).length;
  }

  // Sent orders
  int get _sentOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.sent,
    ).length;
  }

  // Received orders
  int get _receivedOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.received,
    ).length;
  }

  // Returned orders
  int get _returnedOrders {
    return _orders.where(
      (order) => order.status == OrderStatus.returned,
    ).length;
  }

  // Filter and sort borrowing orders
  List<OrderModel> get _filteredOrders {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _orders.where((order) {
      // Match order number or borrower name
      final matchesSearch =
          order.orderNumber.toLowerCase().contains(query) ||
          order.borrowerName.toLowerCase().contains(query);

      // Match order status
      final matchesStatus =
          _selectedStatus == null ||
          order.status == _selectedStatus;

      // Match payment status
      final matchesPayment =
          _selectedPaymentStatus == null ||
          order.paymentStatus == _selectedPaymentStatus;

      return matchesSearch &&
          matchesStatus &&
          matchesPayment;
    }).toList();

    filtered.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return filtered;
  }

  // Reset all filters
  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _selectedPaymentStatus = null;
      _toolbarVersion++;
    });
  }

  // Open order details and handle status update
  Future<void> _showOrderDetails(OrderModel order) async {
    final result = await showDialog<StatusUpdateResult>(
      context: context,

      builder: (dialogContext) {
        return Directionality(
          textDirection:
              AdminSettingsData.instance.isArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,

          child: OrderDetailsDialog(
            order: order,
          ),
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    // Apply the status update
    _updateOrderStatus(order, result);
  }

  // Update order status in shared mock data
  void _updateOrderStatus(
    OrderModel order,
    StatusUpdateResult result,
  ) {
    final isRollback =
        result.status.index < order.status.index;

    // Validate rollback reason
    if (isRollback &&
        (result.reason == null ||
            result.reason!.trim().isEmpty)) {
      _showNotification(
        _t(
          'A correction reason is required.',
          'يجب إدخال سبب تصحيح حالة الطلب.',
        ),

        isError: true,
      );

      return;
    }

    final updated = OrdersMockData.updateOrderStatus(
      order.id,
      result.status,
    );

    // Handle invalid status transition
    if (!updated) {
      _showNotification(
        _t(
          'Unable to update order status.',
          'تعذر تحديث حالة الطلب.',
        ),

        isError: true,
      );

      return;
    }

    // Refresh table and statistics
    setState(() {});

    // Localized order status
    final statusLabel =
        StatusBadge.orderLabel(result.status);

    // Display update confirmation
    _showNotification(
      _t(
        '${order.orderNumber} updated to $statusLabel.',

        'تم تحديث حالة الطلب '
        '${order.orderNumber} إلى $statusLabel.',
      ),
    );
  }

  // Display feedback message
  void _showNotification(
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

  @override
  Widget build(BuildContext context) {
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

          // Orders page header
          _buildHeader(),

          const SizedBox(height: 32),

          // Order statistics
          _buildStatistics(),

          const SizedBox(height: 32),

          // Borrowing orders table
          OrdersTable(
            orders: _filteredOrders,
            onViewDetails: _showOrderDetails,

            // Search and filter controls
            toolbar: OrdersToolbar(
              key: ValueKey(_toolbarVersion),

              selectedStatus: _selectedStatus,

              selectedPaymentStatus:
                  _selectedPaymentStatus,

              onSearchChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },

              onStatusChanged: (value) {
                setState(() {
                  _selectedStatus = value;
                });
              },

              onPaymentChanged: (value) {
                setState(() {
                  _selectedPaymentStatus = value;
                });
              },

              onReset: _resetFilters,
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Orders page header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          _t(
            'Orders Management',
            'إدارة الطلبات',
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
            'Manage and track library borrowing requests.',
            'إدارة ومتابعة طلبات استعارة الكتب.',
          ),

          style: const TextStyle(
            fontSize: 14,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Responsive order statistics
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        const double spacing = 16;

        final int columns = width >= 1100
            ? 5
            : width >= 750
                ? 3
                : width >= 500
                    ? 2
                    : 1;

        final double cardWidth =
            (width - spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: [
            // Total orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Total Orders',
                  'إجمالي الطلبات',
                ),

                value: _totalOrders.toString(),

                subtitle: _t(
                  'All borrowing requests',
                  'جميع طلبات الاستعارة',
                ),

                icon: Icons.receipt_long_outlined,
                color: AdminTheme.primary,
              ),
            ),

            // Preparing orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: StatusBadge.orderLabel(
                  OrderStatus.preparing,
                ),

                value: _preparingOrders.toString(),

                subtitle: _t(
                  'Awaiting shipment',
                  'بانتظار الإرسال',
                ),

                icon: Icons.inventory_2_outlined,
                color: AdminTheme.warning,
              ),
            ),

            // Sent orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: StatusBadge.orderLabel(
                  OrderStatus.sent,
                ),

                value: _sentOrders.toString(),

                subtitle: _t(
                  'Orders in transit',
                  'الطلبات قيد التوصيل',
                ),

                icon: Icons.local_shipping_outlined,
                color: AdminTheme.info,
              ),
            ),

            // Received orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: StatusBadge.orderLabel(
                  OrderStatus.received,
                ),

                value: _receivedOrders.toString(),

                subtitle: _t(
                  'Delivered orders',
                  'الطلبات التي تم تسليمها',
                ),

                icon: Icons.check_circle_outline,
                color: AdminTheme.success,
              ),
            ),

            // Returned orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: StatusBadge.orderLabel(
                  OrderStatus.returned,
                ),

                value: _returnedOrders.toString(),

                subtitle: _t(
                  'Returned to library',
                  'الطلبات المعادة إلى المكتبة',
                ),

                icon: Icons.assignment_return_outlined,
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        );
      },
    );
  }
}