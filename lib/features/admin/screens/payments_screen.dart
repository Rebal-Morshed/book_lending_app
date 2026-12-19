import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/order_model.dart';
import '../data/orders_mock_data.dart';
import '../data/admin_settings_data.dart';

import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/payments/payments_table.dart';
import '../widgets/payments/payments_toolbar.dart';
import '../widgets/payments/payment_details_dialog.dart';
import '../widgets/payments/update_payment_dialog.dart';

class PaymentsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const PaymentsScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<PaymentsScreen> createState() =>
      _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  // Translate payments interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Shared orders data
  final List<OrderModel> _orders =
      OrdersMockData.orders;

  // Search and filter state
  String _searchQuery = '';
  PaymentStatus? _selectedStatus;

  int _toolbarVersion = 0;

  // Calculate total order amounts
  double get _totalAmount {
    return _orders.fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Calculate collected payments
  double get _collectedAmount {
    return _orders.where(
      (order) => order.paymentStatus == PaymentStatus.paid,
    ).fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Calculate outstanding payments
  double get _outstandingAmount {
    return _orders.where(
      (order) => order.paymentStatus == PaymentStatus.unpaid,
    ).fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );
  }

  // Count paid orders
  int get _paidOrders {
    return _orders.where(
      (order) => order.paymentStatus == PaymentStatus.paid,
    ).length;
  }

  // Count unpaid orders
  int get _unpaidOrders {
    return _orders.where(
      (order) => order.paymentStatus == PaymentStatus.unpaid,
    ).length;
  }

  // Filter and sort payment records
  List<OrderModel> get _filteredOrders {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _orders.where((order) {
      final matchesSearch =
          order.orderNumber.toLowerCase().contains(query) ||
          order.borrowerName.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == null ||
          order.paymentStatus == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    // Display newest orders first
    filtered.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return filtered;
  }

  // Reset search and filters
  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _toolbarVersion++;
    });
  }

  // Open payment details and handle updates
  Future<void> _showPaymentDetails(OrderModel order) async {
    final result = await showDialog<PaymentUpdateResult>(
      context: context,
      builder: (dialogContext) {
        return PaymentDetailsDialog(
          order: order,
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    // Apply requested payment update
    _updatePaymentStatus(order, result);
  }

  // Update payment status
  void _updatePaymentStatus(
    OrderModel order,
    PaymentUpdateResult result,
  ) {
    // Read the latest shared order
    final currentOrder =
        OrdersMockData.getOrderById(order.id);

    if (currentOrder == null) {
      _showNotification(
        _t(
          'Order not found.',
          'الطلب غير موجود.',
        ),
        isError: true,
      );

      return;
    }

    // Prevent duplicate status updates
    if (currentOrder.paymentStatus == result.status) {
      _showNotification(
        _t(
          'Payment status is already up to date.',
          'حالة الدفع محدثة بالفعل.',
        ),
      );

      return;
    }

    // Check if this is a payment correction
    final isCorrection =
        currentOrder.paymentStatus == PaymentStatus.paid &&
        result.status == PaymentStatus.unpaid;

    // Validate correction reason
    if (isCorrection &&
        (result.reason == null ||
            result.reason!.trim().isEmpty)) {
      _showNotification(
        _t(
          'A correction reason is required.',
          'يجب إدخال سبب التصحيح.',
        ),
        isError: true,
      );

      return;
    }

    // Update shared mock data
    final updated = OrdersMockData.updatePaymentStatus(
      order.id,
      result.status,
    );

    if (!updated) {
      _showNotification(
        _t(
          'Unable to update payment status.',
          'تعذر تحديث حالة الدفع.',
        ),
        isError: true,
      );

      return;
    }

    // Refresh statistics and payment records
    setState(() {});

    // Localized payment status
    final statusLabel =
        StatusBadge.paymentLabel(result.status);

    // Display confirmation message
    _showNotification(
      _t(
        '${order.orderNumber} marked as $statusLabel.',
        'تم تحديث حالة دفع الطلب '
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

          // Payments page header
          _buildHeader(),

          const SizedBox(height: 32),

          // Payment statistics
          _buildStatistics(),

          const SizedBox(height: 32),

          // Payment records table
          PaymentsTable(
            orders: _filteredOrders,
            onViewDetails: _showPaymentDetails,

            // Search and filter controls
            toolbar: PaymentsToolbar(
              key: ValueKey(_toolbarVersion),
              selectedStatus: _selectedStatus,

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

              onReset: _resetFilters,
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Payments page header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(
            'Payments Management',
            'إدارة الدفعات',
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
            'Manage and monitor library payments.',
            'إدارة ومتابعة الدفعات المالية للمكتبة.',
          ),
          style: const TextStyle(
            fontSize: 14,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Responsive payment statistics
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        const double spacing = 16;

        final int columns = width >= 1000
            ? 4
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
            // Total order amounts
            SizedBox(
              width: cardWidth,
              child: StatCard(
                title: _t(
                  'Total Amount',
                  'المبلغ الإجمالي',
                ),
                value: _totalAmount.toStringAsFixed(2),
                subtitle: _t(
                  'All order amounts',
                  'إجمالي مبالغ الطلبات',
                ),
                icon: Icons.account_balance_wallet_outlined,
                color: AdminTheme.primary,
              ),
            ),

            // Collected payments
            SizedBox(
              width: cardWidth,
              child: StatCard(
                title: _t(
                  'Collected Amount',
                  'المبلغ المحصل',
                ),
                value: _collectedAmount.toStringAsFixed(2),
                subtitle: _t(
                  '$_paidOrders paid orders',
                  'عدد الطلبات المدفوعة: $_paidOrders',
                ),
                icon: Icons.check_circle_outline,
                color: AdminTheme.success,
              ),
            ),

            // Outstanding payments
            SizedBox(
              width: cardWidth,
              child: StatCard(
                title: _t(
                  'Outstanding Amount',
                  'المبلغ المستحق',
                ),
                value: _outstandingAmount.toStringAsFixed(2),
                subtitle: _t(
                  '$_unpaidOrders unpaid orders',
                  'عدد الطلبات غير المدفوعة: $_unpaidOrders',
                ),
                icon: Icons.schedule_outlined,
                color: AdminTheme.warning,
              ),
            ),

            // Paid orders
            SizedBox(
              width: cardWidth,
              child: StatCard(
                title: _t(
                  'Paid Orders',
                  'الطلبات المدفوعة',
                ),
                value: '$_paidOrders / ${_orders.length}',
                subtitle: _t(
                  'Completed payments',
                  'الدفعات المكتملة',
                ),
                icon: Icons.receipt_long_outlined,
                color: AdminTheme.info,
              ),
            ),
          ],
        );
      },
    );
  }
}