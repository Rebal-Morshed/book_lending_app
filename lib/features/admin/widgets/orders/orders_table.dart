import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class OrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  final ValueChanged<OrderModel> onViewDetails;
  final Widget? toolbar;

  const OrdersTable({
    super.key,
    required this.orders,
    required this.onViewDetails,
    this.toolbar,
  });

  // Translate table interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          // Table header
          Text(
            _t(
              'Borrowing Orders',
              'طلبات الاستعارة',
            ),

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _t(
              'View and manage library borrowing requests.',
              'عرض وإدارة طلبات استعارة الكتب.',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Optional search and filter toolbar
          if (toolbar != null) ...[
            toolbar!,
            const SizedBox(height: 24),
          ],

          // Orders table
          if (orders.isEmpty)
            _buildEmptyState()
          else
            _buildTable(),

          const SizedBox(height: 16),

          // Table footer
          Text(
            _t(
              'Showing ${orders.length} orders',
              'عدد الطلبات المعروضة: ${orders.length}',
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

  // Responsive orders table
  Widget _buildTable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
            ),

            child: DataTable(
              headingRowHeight: 48,
              dataRowMinHeight: 64,
              dataRowMaxHeight: 76,
              columnSpacing: 24,
              horizontalMargin: 16,

              // Table heading style
              headingRowColor:
                  WidgetStateProperty.all<Color>(
                AdminTheme.background,
              ),

              headingTextStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AdminTheme.textSecondary,
              ),

              dataTextStyle: const TextStyle(
                fontSize: 13,
                color: AdminTheme.textPrimary,
              ),

              // Localized table columns
              columns: [
                DataColumn(
                  label: Text(
                    _t(
                      'Order ID',
                      'رقم الطلب',
                    ),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Borrower',
                      'المستعير',
                    ),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Books',
                      'الكتب',
                    ),
                  ),

                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Order Date',
                      'تاريخ الطلب',
                    ),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Status',
                      'حالة الطلب',
                    ),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Payment',
                      'حالة الدفع',
                    ),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Actions',
                      'الإجراءات',
                    ),
                  ),
                ),
              ],

              // Table rows
              rows: orders.map((order) {
                return DataRow(
                  key: ValueKey(order.id),

                  cells: [
                    // Order number
                    DataCell(
                      Text(
                        order.orderNumber,

                        textDirection: TextDirection.ltr,

                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.primary,
                        ),
                      ),
                    ),

                    // Borrower information
                    DataCell(
                      _buildBorrowerInfo(order),
                    ),

                    // Number of borrowed books
                    DataCell(
                      Text(
                        order.booksCount.toString(),
                      ),
                    ),

                    // Order creation date
                    DataCell(
                      Text(
                        _formatDate(order.createdAt),

                        textDirection: TextDirection.ltr,
                      ),
                    ),

                    // Localized order status
                    DataCell(
                      StatusBadge.order(order.status),
                    ),

                    // Localized payment status
                    DataCell(
                      StatusBadge.payment(
                        order.paymentStatus,
                      ),
                    ),

                    // Order actions
                    DataCell(
                      Material(
                        color: AdminTheme.primary
                            .withValues(alpha: 0.08),

                        borderRadius:
                            BorderRadius.circular(6),

                        child: IconButton(
                          tooltip: _t(
                            'View order details',
                            'عرض تفاصيل الطلب',
                          ),

                          onPressed: () {
                            onViewDetails(order);
                          },

                          icon: const Icon(
                            Icons.visibility_outlined,
                            color: AdminTheme.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  // Borrower avatar and name
  Widget _buildBorrowerInfo(OrderModel order) {
    final name = order.borrowerName.trim();

    final initials = name.isEmpty
        ? '?'
        : name
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();

    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        CircleAvatar(
          radius: 18,

          backgroundColor: AdminTheme.primary
              .withValues(alpha: 0.10),

          child: Text(
            initials,

            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.primary,
            ),
          ),
        ),

        const SizedBox(width: 12),

        SizedBox(
          width: 135,

          child: Text(
            order.borrowerName,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  // Format order date
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Empty orders state
  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,

      child: Padding(
        padding: const EdgeInsets.all(40),

        child: Column(
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: AdminTheme.textSecondary,
            ),

            const SizedBox(height: 16),

            Text(
              _t(
                'No orders found',
                'لا توجد طلبات',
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
                'Borrowing orders will appear here.',
                'ستظهر طلبات الاستعارة هنا.',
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