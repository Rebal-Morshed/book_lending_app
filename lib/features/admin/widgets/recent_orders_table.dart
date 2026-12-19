
import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/order_model.dart';
import '../data/admin_settings_data.dart';

import 'status_badge.dart';

class RecentOrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  final VoidCallback onViewAll;

  const RecentOrdersTable({
    super.key,
    required this.orders,
    required this.onViewAll,
  });

  // Translate table interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Localized order status badge
  Widget _buildOrderStatusBadge(OrderStatus status) {
    if (!AdminSettingsData.instance.isArabic) {
      return StatusBadge.order(status);
    }

    switch (status) {
      case OrderStatus.preparing:
        return StatusBadge(
          label: 'قيد التجهيز',
          color: AdminTheme.warning,
        );

      case OrderStatus.sent:
        return StatusBadge(
          label: 'تم الإرسال',
          color: AdminTheme.info,
        );

      case OrderStatus.received:
        return StatusBadge(
          label: 'تم الاستلام',
          color: AdminTheme.success,
        );

      case OrderStatus.returned:
        return StatusBadge(
          label: 'تم الإرجاع',
          color: AdminTheme.textSecondary,
        );
    }
  }

  // Localized payment status badge
  Widget _buildPaymentStatusBadge(
    PaymentStatus status,
  ) {
    if (!AdminSettingsData.instance.isArabic) {
      return StatusBadge.payment(status);
    }

    switch (status) {
      case PaymentStatus.paid:
        return StatusBadge(
          label: 'مدفوع',
          color: AdminTheme.success,
        );

      case PaymentStatus.unpaid:
        return StatusBadge(
          label: 'غير مدفوع',
          color: AdminTheme.warning,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort orders from newest to oldest
    final sortedOrders = List<OrderModel>.of(orders)
      ..sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );

    // Show the latest five orders
    final recentOrders =
        sortedOrders.take(5).toList();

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
          _buildHeader(),

          const SizedBox(height: 24),

          // Orders table or empty state
          if (recentOrders.isEmpty)
            _buildEmptyState()
          else
            _buildTable(recentOrders),

          const SizedBox(height: 16),

          // Table footer
          Text(
            _t(
              'Showing ${recentOrders.length} recent orders',
              'عدد الطلبات الحديثة المعروضة: ${recentOrders.length}',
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

  // Recent orders section header
  Widget _buildHeader() {
    return SizedBox(
      width: double.infinity,

      child: Wrap(
        spacing: 16,
        runSpacing: 12,

        alignment: WrapAlignment.spaceBetween,

        crossAxisAlignment:
            WrapCrossAlignment.center,

        children: [
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Text(
                _t(
                  'Recent Orders',
                  'الطلبات الأخيرة',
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
                  'Latest borrowing requests from your library.',
                  'أحدث طلبات الاستعارة في المكتبة.',
                ),

                style: const TextStyle(
                  fontSize: 12,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ],
          ),

          // Navigate to orders management
          TextButton.icon(
            onPressed: onViewAll,

            icon: Icon(
              AdminSettingsData.instance.isArabic
                  ? Icons.arrow_back_rounded
                  : Icons.arrow_forward_rounded,

              size: 18,
            ),

            label: Text(
              _t(
                'View all orders',
                'عرض جميع الطلبات',
              ),
            ),

            style: TextButton.styleFrom(
              foregroundColor: AdminTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  // Responsive orders table
  Widget _buildTable(List<OrderModel> recentOrders) {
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
              dataRowMinHeight: 60,
              dataRowMaxHeight: 72,
              columnSpacing: 28,
              horizontalMargin: 16,

              // Table heading background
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
                    _t('Order ID', 'رقم الطلب'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Borrower', 'المستعير'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Books', 'الكتب'),
                  ),
                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t('Date', 'التاريخ'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Status', 'الحالة'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Payment', 'الدفع'),
                  ),
                ),
              ],

              // Table rows
              rows: recentOrders.map((order) {
                return DataRow(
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

                    // Borrower name
                    DataCell(
                      Text(order.borrowerName),
                    ),

                    // Number of books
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
                      _buildOrderStatusBadge(
                        order.status,
                      ),
                    ),

                    // Localized payment status
                    DataCell(
                      _buildPaymentStatusBadge(
                        order.paymentStatus,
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

  // Format order date
  String _formatDate(DateTime date) {
    final day =
        date.day.toString().padLeft(2, '0');

    final month =
        date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Empty orders state
  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,

      child: Padding(
        padding: const EdgeInsets.all(32),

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
                'No recent orders',
                'لا توجد طلبات حديثة',
              ),

              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AdminTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _t(
                'New borrowing requests will appear here.',
                'ستظهر طلبات الاستعارة الجديدة هنا.',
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
