import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/book_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class BookDetailsDialog extends StatelessWidget {
  final BookModel book;

  const BookDetailsDialog({
    super.key,
    required this.book,
  });

  // Translate dialog interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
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
            maxWidth: 560,
          ),

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Dialog header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t(
                          'Book Details',
                          'تفاصيل الكتاب',
                        ),

                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AdminTheme.textPrimary,
                        ),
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
                ),

                const SizedBox(height: 12),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // Book identity
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Container(
                      width: 80,
                      height: 105,

                      decoration: BoxDecoration(
                        color: AdminTheme.primary.withValues(
                          alpha: 0.08,
                        ),

                        borderRadius: BorderRadius.circular(10),
                      ),

                      child: const Icon(
                        Icons.menu_book_outlined,
                        size: 42,
                        color: AdminTheme.primary,
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            book.bookNumber,
                            textDirection: TextDirection.ltr,

                            style: const TextStyle(
                              fontSize: 12,
                              color: AdminTheme.textSecondary,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            book.title,

                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AdminTheme.textPrimary,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            book.author.name,

                            style: const TextStyle(
                              fontSize: 14,
                              color: AdminTheme.textSecondary,
                            ),
                          ),

                          const SizedBox(height: 12),

                          StatusBadge(
                            label: book.isAvailable
                                ? _t(
                                    'Available',
                                    'متاح',
                                  )
                                : _t(
                                    'Out of Stock',
                                    'نافد المخزون',
                                  ),

                            color: book.isAvailable
                                ? AdminTheme.success
                                : AdminTheme.error,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 20),

                // Book information
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        constraints.maxWidth >= 350 ? 2 : 1;

                    final width = (
                      constraints.maxWidth -
                      12 * (columns - 1)
                    ) / columns;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,

                      children: [
                        SizedBox(
                          width: width,

                          child: _buildInfoCard(
                            label: _t(
                              'Category',
                              'التصنيف',
                            ),

                            value: book.category.name,
                            icon: Icons.category_outlined,
                          ),
                        ),

                        SizedBox(
                          width: width,

                          child: _buildInfoCard(
                            label: _t(
                              'Stock Quantity',
                              'عدد النسخ المتاحة',
                            ),

                            value: _t(
                              '${book.stockQuantity} copies',
                              '${book.stockQuantity} نسخة',
                            ),

                            icon: Icons.inventory_2_outlined,
                          ),
                        ),

                        SizedBox(
                          width: width,

                          child: _buildInfoCard(
                            label: _t(
                              'Price',
                              'السعر',
                            ),

                            value: book.price.toStringAsFixed(2),
                            icon: Icons.payments_outlined,
                            valueDirection: TextDirection.ltr,
                          ),
                        ),

                        SizedBox(
                          width: width,

                          child: _buildInfoCard(
                            label: _t(
                              'Added on',
                              'تاريخ الإضافة',
                            ),

                            value: _formatDate(book.createdAt),
                            icon: Icons.calendar_today_outlined,
                            valueDirection: TextDirection.ltr,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Book description
                Text(
                  _t(
                    'Description',
                    'الوصف',
                  ),

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textPrimary,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  book.description == null ||
                          book.description!.trim().isEmpty
                      ? _t(
                          'No description available.',
                          'لا يوجد وصف متاح.',
                        )
                      : book.description!,

                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AdminTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 16),

                // Close button
                Align(
                  alignment: AlignmentDirectional.centerEnd,

                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },

                    child: Text(
                      _t('Close', 'إغلاق'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Reusable information card
  Widget _buildInfoCard({
    required String label,
    required String value,
    required IconData icon,
    TextDirection? valueDirection,
  }) {
    return Container(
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

          const SizedBox(height: 6),

          Text(
            value,
            textDirection: valueDirection,

            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // Format book creation date
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}