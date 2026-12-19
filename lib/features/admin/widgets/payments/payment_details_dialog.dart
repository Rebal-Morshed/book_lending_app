import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';
import 'update_payment_dialog.dart';

class PaymentDetailsDialog extends StatelessWidget {
  final OrderModel order;

  const PaymentDetailsDialog({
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

  // Payment information
  bool get _isPaid {
    return order.paymentStatus == PaymentStatus.paid;
  }

  double get _paidAmount {
    return _isPaid ? order.totalAmount : 0.0;
  }

  double get _outstandingAmount {
    return _isPaid ? 0.0 : order.totalAmount;
  }

  // Open payment update dialog
  Future<void> _showUpdatePayment(
    BuildContext context,
  ) async {
    final result = await showDialog<PaymentUpdateResult>(
      context: context,
      builder: (dialogContext) {
        return UpdatePaymentDialog(
          order: order,
        );
      },
    );

    if (result == null || !context.mounted) {
      return;
    }

    // Return payment update to PaymentsScreen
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
            maxWidth: 600,
          ),

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                _buildInformation(),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // Payment summary
                _buildPaymentSummary(),

                const SizedBox(height: 24),

                // Payment progress
                _buildPaymentProgress(),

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
            color: AdminTheme.primary
                .withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.payments_outlined,
            size: 26,
            color: AdminTheme.primary,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t(
                  'Payment Details',
                  'تفاصيل الدفع',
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

        IconButton(
          tooltip: _t('Close', 'إغلاق'),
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
                _t('Borrower', 'المستعير'),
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

  // Responsive order information
  Widget _buildInformation() {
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

            SizedBox(
              width: width,
              child: _buildInfoCard(
                label: _t(
                  'Order Status',
                  'حالة الطلب',
                ),
                icon: Icons.local_shipping_outlined,
                value: StatusBadge.order(order.status),
              ),
            ),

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

  // Payment amounts summary
  Widget _buildPaymentSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(
            'Payment Summary',
            'ملخص الدفع',
          ),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textPrimary,
          ),
        ),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AdminTheme.primary
                .withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AdminTheme.border,
            ),
          ),

          child: Column(
            children: [
              // Total order amount
              _buildAmountRow(
                label: _t(
                  'Total Amount',
                  'المبلغ الإجمالي',
                ),
                amount: order.totalAmount,
                color: AdminTheme.textPrimary,
              ),

              const SizedBox(height: 16),

              // Paid amount
              _buildAmountRow(
                label: _t(
                  'Paid Amount',
                  'المبلغ المدفوع',
                ),
                amount: _paidAmount,
                color: AdminTheme.success,
              ),

              const SizedBox(height: 16),
              const Divider(color: AdminTheme.border),
              const SizedBox(height: 16),

              // Outstanding amount
              _buildAmountRow(
                label: _t(
                  'Outstanding Amount',
                  'المبلغ المستحق',
                ),
                amount: _outstandingAmount,
                color: _outstandingAmount > 0
                    ? AdminTheme.warning
                    : AdminTheme.success,
                large: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Reusable amount row
  Widget _buildAmountRow({
    required String label,
    required double amount,
    required Color color,
    bool large = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: large ? 15 : 13,
              fontWeight: large
                  ? FontWeight.w600
                  : FontWeight.normal,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Text(
          amount.toStringAsFixed(2),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: large ? 24 : 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // Payment completion progress
  Widget _buildPaymentProgress() {
    final progress = _isPaid ? 1.0 : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _t(
                  'Payment Progress',
                  'تقدم عملية الدفع',
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AdminTheme.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: AdminTheme.border,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AdminTheme.success,
            ),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          _isPaid
              ? _t(
                  'Payment completed.',
                  'تم إكمال عملية الدفع.',
                )
              : _t(
                  'Awaiting full payment.',
                  'بانتظار دفع كامل المبلغ.',
                ),
          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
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
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(
              _t('Close', 'إغلاق'),
            ),
          ),

          ElevatedButton.icon(
            onPressed: () {
              _showUpdatePayment(context);
            },

            icon: Icon(
              _isPaid
                  ? Icons.edit_outlined
                  : Icons.check_circle_outline,
              size: 18,
            ),

            label: Text(
              _isPaid
                  ? _t(
                      'Correct Payment',
                      'تصحيح حالة الدفع',
                    )
                  : _t(
                      'Mark as Paid',
                      'تحديد كمدفوع',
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