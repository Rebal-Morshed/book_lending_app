
import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/book_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class BooksTable extends StatelessWidget {
  final List<BookModel> books;
  final ValueChanged<BookModel> onViewDetails;
  final ValueChanged<BookModel> onEdit;
  final ValueChanged<BookModel> onDelete;
  final Widget? toolbar;

  const BooksTable({
    super.key,
    required this.books,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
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
              'Library Inventory',
              'مخزون المكتبة',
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
              'View and manage available books.',
              'عرض وإدارة الكتب المتاحة.',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Search and filter toolbar
          if (toolbar != null) ...[
            toolbar!,
            const SizedBox(height: 24),
          ],

          // Table content
          if (books.isEmpty)
            _buildEmptyState()
          else
            _buildTable(),

          const SizedBox(height: 16),

          // Table footer
          Text(
            _t(
              'Showing ${books.length} books',
              'عدد الكتب المعروضة: ${books.length}',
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

  // Responsive books table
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
              dataRowMinHeight: 68,
              dataRowMaxHeight: 80,
              columnSpacing: 24,
              horizontalMargin: 16,

              // Table heading style
              headingRowColor: WidgetStateProperty.all<Color>(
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
                      'Book / Author',
                      'الكتاب / المؤلف',
                    ),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Category', 'التصنيف'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Stock', 'المخزون'),
                  ),
                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t('Price', 'السعر'),
                  ),
                  numeric: true,
                ),

                DataColumn(
                  label: Text(
                    _t('Status', 'الحالة'),
                  ),
                ),

                DataColumn(
                  label: Text(
                    _t('Actions', 'الإجراءات'),
                  ),
                ),
              ],

              // Table rows
              rows: books.map((book) {
                return DataRow(
                  key: ValueKey(book.id),

                  cells: [
                    // Book information
                    DataCell(
                      _buildBookInfo(book),
                    ),

                    // Book category
                    DataCell(
                      Text(book.category.name),
                    ),

                    // Available stock
                    DataCell(
                      Text(
                        book.stockQuantity.toString(),

                        style: TextStyle(
                          fontWeight: FontWeight.w600,

                          color: book.isAvailable
                              ? AdminTheme.textPrimary
                              : AdminTheme.error,
                        ),
                      ),
                    ),

                    // Book price
                    DataCell(
                      Text(
                        book.price.toStringAsFixed(2),
                        textDirection: TextDirection.ltr,
                      ),
                    ),

                    // Availability status
                    DataCell(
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
                    ),

                    // Book actions
                    DataCell(
                      _buildActions(book),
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

  // Book title and author
  Widget _buildBookInfo(BookModel book) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 46,

          decoration: BoxDecoration(
            color: AdminTheme.primary.withValues(
              alpha: 0.08,
            ),

            borderRadius: BorderRadius.circular(6),
          ),

          child: const Icon(
            Icons.menu_book_outlined,
            color: AdminTheme.primary,
            size: 22,
          ),
        ),

        const SizedBox(width: 12),

        SizedBox(
          width: 190,

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                book.title,
                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                book.author.name,
                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontSize: 12,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Book action buttons
  Widget _buildActions(BookModel book) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        // View details
        _buildActionButton(
          icon: Icons.visibility_outlined,
          color: AdminTheme.primary,

          tooltip: _t(
            'View book details',
            'عرض تفاصيل الكتاب',
          ),

          onPressed: () => onViewDetails(book),
        ),

        const SizedBox(width: 8),

        // Edit book
        _buildActionButton(
          icon: Icons.edit_outlined,
          color: AdminTheme.info,

          tooltip: _t(
            'Edit book',
            'تعديل الكتاب',
          ),

          onPressed: () => onEdit(book),
        ),

        const SizedBox(width: 8),

        // Delete book
        _buildActionButton(
          icon: Icons.delete_outline,
          color: AdminTheme.error,

          tooltip: _t(
            'Delete book',
            'حذف الكتاب',
          ),

          onPressed: () => onDelete(book),
        ),
      ],
    );
  }

  // Reusable action button
  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(6),

      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,

        icon: Icon(
          icon,
          color: color,
          size: 19,
        ),

        constraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),

        padding: const EdgeInsets.all(8),
      ),
    );
  }

  // Empty inventory state
  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,

      child: Padding(
        padding: const EdgeInsets.all(40),

        child: Column(
          children: [
            const Icon(
              Icons.library_books_outlined,
              size: 48,
              color: AdminTheme.textSecondary,
            ),

            const SizedBox(height: 16),

            Text(
              _t(
                'No books found',
                'لا توجد كتب',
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
                'Try changing your filters or adding a new book.',
                'جرّب تغيير الفلاتر أو إضافة كتاب جديد.',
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
