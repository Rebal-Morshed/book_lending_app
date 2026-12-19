import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class PaymentsTable extends StatelessWidget {
  final List<OrderModel> orders;
  final ValueChanged<OrderModel> onViewDetails;
  final Widget? toolbar;

  const PaymentsTable({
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
              'Payment Records',
              'سجلات الدفع',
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
              'Track paid and outstanding order amounts.',
              'متابعة مبالغ الطلبات المدفوعة والمستحقة.',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Search and filter controls
          if (toolbar != null) ...[
            toolbar!,
            const SizedBox(height: 24),
          ],

          // Payment records
          if (orders.isEmpty)
            _buildEmptyState()
          else
            _buildTable(),

          const SizedBox(height: 16),

          // Table footer
          Text(
            _t(
              'Showing ${orders.length} payment records',
              'عدد سجلات الدفع المعروضة: ${orders.length}',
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

  // Responsive payments table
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
              horizontalMargin: 16,
              columnSpacing: 24,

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

              // Localized payment table columns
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
                    _t(
                      'Total Amount',
                      'المبلغ الإجمالي',
                    ),
                  ),
                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Paid',
                      'المبلغ المدفوع',
                    ),
                  ),
                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t(
                      'Outstanding',
                      'المبلغ المستحق',
                    ),
                  ),
                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t('Status', 'حالة الدفع'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Actions', 'الإجراءات'),
                  ),
                ),
              ],

              // Payment records
              rows: orders.map((order) {
                final isPaid =
                    order.paymentStatus == PaymentStatus.paid;

                final paidAmount =
                    isPaid ? order.totalAmount : 0.0;

                final outstandingAmount =
                    isPaid ? 0.0 : order.totalAmount;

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

                    // Number of ordered books
                    DataCell(
                      Text(order.booksCount.toString()),
                    ),

                    // Total order amount
                    DataCell(
                      Text(
                        order.totalAmount.toStringAsFixed(2),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Collected amount
                    DataCell(
                      Text(
                        paidAmount.toStringAsFixed(2),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AdminTheme.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Outstanding amount
                    DataCell(
                      Text(
                        outstandingAmount.toStringAsFixed(2),
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: outstandingAmount > 0
                              ? AdminTheme.warning
                              : AdminTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Payment status
                    DataCell(
                      StatusBadge.payment(
                        order.paymentStatus,
                      ),
                    ),

                    // Payment details action
                    DataCell(
                      Material(
                        color: AdminTheme.primary
                            .withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                        child: IconButton(
                          tooltip: _t(
                            'View payment details',
                            'عرض تفاصيل الدفع',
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

  // Empty payment records state
  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Icon(
              Icons.payments_outlined,
              size: 48,
              color: AdminTheme.textSecondary,
            ),

            const SizedBox(height: 16),

            Text(
              _t(
                'No payment records found',
                'لا توجد سجلات دفع',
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
                'Try changing your search or filters.',
                'جرّب تغيير البحث أو الفلاتر.',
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