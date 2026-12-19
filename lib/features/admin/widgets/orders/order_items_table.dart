import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/loan_item_model.dart';
import '../../data/admin_settings_data.dart';

class OrderItemsTable extends StatelessWidget {
  final List<LoanItemModel> items;

  const OrderItemsTable({
    super.key,
    required this.items,
  });

  // Translate table interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Calculate total ordered copies
  int get _totalQuantity {
    return items.fold<int>(
      0,
      (total, item) => total + item.quantity,
    );
  }

  // Calculate total order amount
  double get _totalAmount {
    return items.fold<double>(
      0,
      (total, item) => total + item.totalPrice,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        // Ordered books header
        Text(
          _t(
            'Ordered Books',
            'الكتب المطلوبة',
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
            '${items.length} different book titles',
            'عدد عناوين الكتب المختلفة: ${items.length}',
          ),

          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 16),

        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),

            child: Text(
              _t(
                'Book details are not available.',
                'تفاصيل الكتب غير متاحة.',
              ),

              style: const TextStyle(
                color: AdminTheme.textSecondary,
              ),
            ),
          )
        else ...[
          // Ordered books table
          Container(
            width: double.infinity,

            decoration: BoxDecoration(
              border: Border.all(
                color: AdminTheme.border,
              ),

              borderRadius: BorderRadius.circular(10),
            ),

            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),

                    child: DataTable(
                      headingRowHeight: 44,
                      dataRowMinHeight: 64,
                      dataRowMaxHeight: 80,
                      horizontalMargin: 12,
                      columnSpacing: 16,

                      headingRowColor:
                          WidgetStateProperty.all(
                        AdminTheme.background,
                      ),

                      // Localized table columns
                      columns: [
                        DataColumn(
                          label: Text(
                            _t(
                              'Book',
                              'الكتاب',
                            ),
                          ),
                        ),

                        DataColumn(
                          label: Text(
                            _t(
                              'Qty',
                              'الكمية',
                            ),
                          ),

                          numeric: true,
                        ),

                        DataColumn(
                          label: Text(
                            _t(
                              'Price',
                              'السعر',
                            ),
                          ),

                          numeric: true,
                        ),

                        DataColumn(
                          label: Text(
                            _t(
                              'Total',
                              'الإجمالي',
                            ),
                          ),

                          numeric: true,
                        ),
                      ],

                      // Table rows
                      rows: items.map((item) {
                        return DataRow(
                          cells: [
                            // Book information
                            DataCell(
                              _buildBookInfo(item),
                            ),

                            // Requested quantity
                            DataCell(
                              Text(
                                item.quantity.toString(),
                              ),
                            ),

                            // Book unit price
                            DataCell(
                              Text(
                                item.unitPrice
                                    .toStringAsFixed(2),

                                textDirection:
                                    TextDirection.ltr,
                              ),
                            ),

                            // Total item price
                            DataCell(
                              Text(
                                item.totalPrice
                                    .toStringAsFixed(2),

                                textDirection:
                                    TextDirection.ltr,

                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.w600,

                                  color: AdminTheme.primary,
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
            ),
          ),

          const SizedBox(height: 16),

          // Order totals
          _buildTotals(),
        ],
      ],
    );
  }

  // Book title and author
  Widget _buildBookInfo(LoanItemModel item) {
    return SizedBox(
      width: 180,

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            item.bookTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            item.authorName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 11,
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Total copies and order price
  Widget _buildTotals() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AdminTheme.primary.withValues(
          alpha: 0.05,
        ),

        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [
              // Total ordered copies
              Expanded(
                child: Text(
                  _t(
                    'Total Books',
                    'إجمالي عدد النسخ',
                  ),

                  style: const TextStyle(
                    color: AdminTheme.textSecondary,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                _totalQuantity.toString(),

                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: AdminTheme.border),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [
              // Total order amount
              Expanded(
                child: Text(
                  _t(
                    'Total Amount',
                    'المبلغ الإجمالي',
                  ),

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textPrimary,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                _totalAmount.toStringAsFixed(2),

                textDirection: TextDirection.ltr,

                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}