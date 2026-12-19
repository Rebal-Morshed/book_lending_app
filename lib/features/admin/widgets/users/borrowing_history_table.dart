import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/user_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class BorrowingHistoryTable extends StatelessWidget {
  final List<UserBorrowingRecord> records;
  final bool showReturnDate;

  const BorrowingHistoryTable({
    super.key,
    required this.records,
    this.showReturnDate = true,
  });

  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Format record date
  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Borrowing record status
  Widget _buildStatus(UserBorrowingRecord record) {
    if (record.isOverdue) {
      return StatusBadge(
        label: _t('Overdue', 'متأخر'),
        color: AdminTheme.error,
      );
    }

    return StatusBadge.order(record.status);
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),

        decoration: BoxDecoration(
          color: AdminTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminTheme.border),
        ),

        child: Column(
          children: [
            const Icon(
              Icons.menu_book_outlined,
              size: 36,
              color: AdminTheme.textSecondary,
            ),

            const SizedBox(height: 12),

            Text(
              _t(
                'No borrowing records available.',
                'لا توجد سجلات استعارة متاحة.',
              ),

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 13,
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminTheme.border),
      ),

      clipBehavior: Clip.antiAlias,

      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,

            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
              ),

              child: DataTable(
                horizontalMargin: 14,
                columnSpacing: 20,
                headingRowHeight: 48,
                dataRowMinHeight: 60,
                dataRowMaxHeight: 76,

                headingRowColor:
                    const WidgetStatePropertyAll(
                  AdminTheme.background,
                ),

                headingTextStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textSecondary,
                ),

                columns: [
                  DataColumn(
                    label: Text(
                      _t('Book', 'الكتاب'),
                    ),
                  ),

                  DataColumn(
                    label: Text(
                      _t('Order', 'الطلب'),
                    ),
                  ),

                  DataColumn(
                    label: Text(
                      _t('Qty', 'الكمية'),
                    ),
                  ),

                  DataColumn(
                    label: Text(
                      _t('Request Date', 'تاريخ الطلب'),
                    ),
                  ),

                  DataColumn(
                    label: Text(
                      _t('Due Date', 'موعد الإرجاع'),
                    ),
                  ),

                  if (showReturnDate)
                    DataColumn(
                      label: Text(
                        _t('Returned At', 'الإرجاع الفعلي'),
                      ),
                    ),

                  DataColumn(
                    label: Text(
                      _t('Status', 'الحالة'),
                    ),
                  ),
                ],

                rows: records.map(_buildRow).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  // Build individual borrowing record
  DataRow _buildRow(UserBorrowingRecord record) {
    return DataRow(
      cells: [
        // Borrowed book title
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 180,
            ),

            child: Text(
              record.bookTitle,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AdminTheme.textPrimary,
              ),
            ),
          ),
        ),

        // Related order number
        DataCell(
          Text(
            record.orderNumber,
            textDirection: TextDirection.ltr,

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.primary,
            ),
          ),
        ),

        // Number of copies
        DataCell(
          Text(record.quantity.toString()),
        ),

        // Borrowing request date
        DataCell(
          Text(
            _formatDate(record.requestedAt),
            textDirection: TextDirection.ltr,
          ),
        ),

        // Expected return date
        DataCell(
          Text(
            _formatDate(record.dueDate),
            textDirection: TextDirection.ltr,

            style: TextStyle(
              color: record.isOverdue
                  ? AdminTheme.error
                  : AdminTheme.textPrimary,
            ),
          ),
        ),

        // Actual return date
        if (showReturnDate)
          DataCell(
            Text(
              _formatDate(record.returnedAt),
              textDirection: TextDirection.ltr,
            ),
          ),

        // Current borrowing status
        DataCell(
          _buildStatus(record),
        ),
      ],
    );
  }
}