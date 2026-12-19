import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';
import 'order_items_table.dart';
import 'update_status_dialog.dart';

class OrderDetailsDialog extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsDialog({
    super.key,
    required this.order,
  });

  // Translate dialog interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Open status update confirmation
  Future<void> _showUpdateStatus(
    BuildContext context,
  ) async {
    final result = await showDialog<StatusUpdateResult>(
      context: context,

      builder: (dialogContext) {
        return UpdateStatusDialog(
          order: order,
        );
      },
    );

    if (result == null || !context.mounted) {
      return;
    }

    // Return the requested update to OrdersScreen
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AdminSettingsData.instance.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,

      child: Dialog(
        backgroundColor: AdminTheme.surface,
        insetPadding: const EdgeInsets.all(20),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 720,
          ),

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                // Dialog header
                _buildHeader(context),

                const SizedBox(height: 20),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // Borrower information
                _buildBorrowerInfo(),

                const SizedBox(height: 24),

                // General order information
                _buildOrderInformation(),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // Books included in the order
                OrderItemsTable(
                  items: order.items,
                ),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 20),

                // Order lifecycle
                Text(
                  _t(
                    'Order Progress',
                    'مراحل تقدم الطلب',
                  ),

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textPrimary,
                  ),
                ),

                const SizedBox(height: 24),

                _buildProgress(),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 16),

                // Dialog actions
                _buildActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Dialog header
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,

          decoration: BoxDecoration(
            color: AdminTheme.primary.withValues(
              alpha: 0.10,
            ),

            borderRadius: BorderRadius.circular(10),
          ),

          child: const Icon(
            Icons.receipt_long_outlined,
            color: AdminTheme.primary,
            size: 26,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                _t(
                  'Order Details',
                  'تفاصيل الطلب',
                ),

                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                order.orderNumber,

                textDirection: TextDirection.ltr,

                style: const TextStyle(
                  fontSize: 13,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),

        // Close dialog button
        IconButton(
          tooltip: _t(
            'Close',
            'إغلاق',
          ),

          onPressed: () {
            Navigator.of(context).pop();
          },

          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  // Borrower information
  Widget _buildBorrowerInfo() {
    final name = order.borrowerName.trim();

    final initials = name.isEmpty
        ? '?'
        : name
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();

    return Row(
      children: [
        CircleAvatar(
          radius: 28,

          backgroundColor: AdminTheme.primary
              .withValues(alpha: 0.10),

          child: Text(
            initials,

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AdminTheme.primary,
            ),
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                _t(
                  'Borrower',
                  'المستعير',
                ),

                style: const TextStyle(
                  fontSize: 12,
                  color: AdminTheme.textSecondary,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                order.borrowerName,

                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Responsive information cards
  Widget _buildOrderInformation() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= 350 ? 2 : 1;

        const double spacing = 12;

        final width =
            (constraints.maxWidth -
                    spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: [
            // Order creation date
            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t(
                  'Order Date',
                  'تاريخ الطلب',
                ),

                icon: Icons.calendar_today_outlined,

                value: Text(
                  _formatDate(order.createdAt),

                  textDirection: TextDirection.ltr,

                  style: _valueStyle,
                ),
              ),
            ),

            // Number of ordered books
            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t(
                  'Books Count',
                  'عدد النسخ المطلوبة',
                ),

                icon: Icons.menu_book_outlined,

                value: Text(
                  _t(
                    '${order.booksCount} books',
                    '${order.booksCount} نسخة',
                  ),

                  style: _valueStyle,
                ),
              ),
            ),

            // Current order status
            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t(
                  'Order Status',
                  'حالة الطلب',
                ),

                icon: Icons.local_shipping_outlined,

                value: StatusBadge.order(
                  order.status,
                ),
              ),
            ),

            // Current payment status
            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t(
                  'Payment Status',
                  'حالة الدفع',
                ),

                icon: Icons.payments_outlined,

                value: StatusBadge.payment(
                  order.paymentStatus,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Shared value style
  TextStyle get _valueStyle => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AdminTheme.textPrimary,
      );

  // Reusable information card
  Widget _buildInfoCard({
    required String label,
    required IconData icon,
    required Widget value,
  }) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 110,
      ),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AdminTheme.background,

        borderRadius: BorderRadius.circular(8),

        border: Border.all(
          color: AdminTheme.border,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            icon,
            size: 20,
            color: AdminTheme.primary,
          ),

          const SizedBox(height: 10),

          Text(
            label,

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 8),

          value,
        ],
      ),
    );
  }

  // Order lifecycle progress
  Widget _buildProgress() {
    final statuses = OrderStatus.values;
    final currentIndex = order.status.index;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          for (int i = 0; i < statuses.length; i++) ...[
            SizedBox(
              width: 85,

              child: _buildProgressStep(
                status: statuses[i],
                index: i,
                isReached: i <= currentIndex,
                isCurrent: i == currentIndex,
              ),
            ),

            // Progress connector
            if (i < statuses.length - 1)
              Padding(
                padding: const EdgeInsets.only(
                  top: 16,
                ),

                child: Container(
                  width: 40,
                  height: 3,

                  decoration: BoxDecoration(
                    color: i < currentIndex
                        ? AdminTheme.success
                        : AdminTheme.border,

                    borderRadius:
                        BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // Individual progress step
  Widget _buildProgressStep({
    required OrderStatus status,
    required int index,
    required bool isReached,
    required bool isCurrent,
  }) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,

          decoration: BoxDecoration(
            shape: BoxShape.circle,

            color: isReached
                ? AdminTheme.primary
                : AdminTheme.background,

            border: Border.all(
              color: isReached
                  ? AdminTheme.primary
                  : AdminTheme.border,
            ),
          ),

          alignment: Alignment.center,

          child: isReached
              ? const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 20,
                )
              : Text(
                  '${index + 1}',

                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                  ),
                ),
        ),

        const SizedBox(height: 10),

        // Localized progress step label
        Text(
          StatusBadge.orderLabel(status),

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 11,

            fontWeight: isCurrent
                ? FontWeight.bold
                : FontWeight.normal,

            color: isReached
                ? AdminTheme.primary
                : AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Dialog action buttons
  Widget _buildActions(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,

      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.end,

        children: [
          // Close order details
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },

            child: Text(
              _t(
                'Close',
                'إغلاق',
              ),
            ),
          ),

          // Update order status
          ElevatedButton.icon(
            onPressed: () {
              _showUpdateStatus(context);
            },

            icon: const Icon(
              Icons.edit_outlined,
              size: 18,
            ),

            label: Text(
              _t(
                'Update Status',
                'تحديث الحالة',
              ),
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Format order date
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}