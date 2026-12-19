
import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/category_model.dart';
import '../../data/admin_settings_data.dart';

class BooksToolbar extends StatelessWidget {
  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final String stockFilter;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<int?> onCategoryChanged;
  final ValueChanged<String> onStockFilterChanged;
  final VoidCallback onReset;

  const BooksToolbar({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.stockFilter,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onStockFilterChanged,
    required this.onReset,
  });

  // Translate toolbar interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop =
            constraints.maxWidth >= 850;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,

          children: [
            // Search field
            SizedBox(
              width: isDesktop
                  ? 300
                  : constraints.maxWidth,

              child: TextFormField(
                onChanged: onSearchChanged,

                decoration: _inputDecoration(
                  hint: _t(
                    'Search books or authors...',
                    'البحث عن كتب أو مؤلفين...',
                  ),

                  icon: Icons.search_rounded,
                ),
              ),
            ),

            // Category filter
            SizedBox(
              width: isDesktop
                  ? 200
                  : constraints.maxWidth,

              child: DropdownButtonFormField<int>(
                initialValue: selectedCategoryId ?? 0,
                isExpanded: true,

                decoration: _inputDecoration(
                  hint: _t(
                    'Category',
                    'التصنيف',
                  ),

                  icon: Icons.category_outlined,
                ),

                items: [
                  DropdownMenuItem<int>(
                    value: 0,

                    child: Text(
                      _t(
                        'All Categories',
                        'جميع التصنيفات',
                      ),
                    ),
                  ),

                  ...categories.map(
                    (category) => DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  ),
                ],

                onChanged: (value) {
                  onCategoryChanged(
                    value == 0 ? null : value,
                  );
                },
              ),
            ),

            // Stock availability filter
            SizedBox(
              width: isDesktop
                  ? 190
                  : constraints.maxWidth,

              child: DropdownButtonFormField<String>(
                initialValue: stockFilter,
                isExpanded: true,

                decoration: _inputDecoration(
                  hint: _t(
                    'Stock status',
                    'حالة المخزون',
                  ),

                  icon: Icons.inventory_2_outlined,
                ),

                items: [
                  DropdownMenuItem<String>(
                    value: 'all',

                    child: Text(
                      _t(
                        'All Statuses',
                        'جميع الحالات',
                      ),
                    ),
                  ),

                  DropdownMenuItem<String>(
                    value: 'available',

                    child: Text(
                      _t(
                        'Available',
                        'متاح',
                      ),
                    ),
                  ),

                  DropdownMenuItem<String>(
                    value: 'out_of_stock',

                    child: Text(
                      _t(
                        'Out of Stock',
                        'نافد المخزون',
                      ),
                    ),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    onStockFilterChanged(value);
                  }
                },
              ),
            ),

            // Reset filters
            IconButton(
              onPressed: onReset,

              tooltip: _t(
                'Reset filters',
                'إعادة ضبط الفلاتر',
              ),

              icon: const Icon(
                Icons.restart_alt_rounded,
                color: AdminTheme.primary,
              ),
            ),
          ],
        );
      },
    );
  }

  // Shared input decoration
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(
        fontSize: 13,
        color: AdminTheme.textSecondary,
      ),

      prefixIcon: Icon(
        icon,
        size: 20,
        color: AdminTheme.primary,
      ),

      filled: true,
      fillColor: AdminTheme.surface,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.border,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.primary,
        ),
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
