import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/author_model.dart';
import '../../models/category_model.dart';
import '../../data/admin_settings_data.dart';

import 'book_form.dart';

class AddBookDialog extends StatelessWidget {
  final List<AuthorModel> authors;
  final List<CategoryModel> categories;

  const AddBookDialog({
    super.key,
    required this.authors,
    required this.categories,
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
            maxWidth: 600,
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
                        Icons.add_box_outlined,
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
                              'Add New Book',
                              'إضافة كتاب جديد',
                            ),

                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AdminTheme.textPrimary,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            _t(
                              'Fill in the book information below.',
                              'أدخل معلومات الكتاب في الحقول التالية.',
                            ),

                            style: const TextStyle(
                              fontSize: 12,
                              color: AdminTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Close dialog button
                    IconButton(
                      tooltip: _t('Close', 'إغلاق'),

                      onPressed: () {
                        Navigator.of(context).pop();
                      },

                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Divider(
                  color: AdminTheme.border,
                ),

                const SizedBox(height: 24),

                // Book information form
                BookForm(
                  authors: authors,
                  categories: categories,

                  // Return validated book
                  onSave: (book) {
                    Navigator.of(context).pop(book);
                  },

                  // Cancel book creation
                  onCancel: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}