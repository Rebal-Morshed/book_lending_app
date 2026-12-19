import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/book_model.dart';
import '../../data/admin_settings_data.dart';

class DeleteBookDialog extends StatelessWidget {
  final BookModel book;

  const DeleteBookDialog({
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
            maxWidth: 420,
          ),

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Delete icon
                Container(
                  width: 56,
                  height: 56,

                  decoration: BoxDecoration(
                    color: AdminTheme.error.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AdminTheme.error,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 20),

                // Confirmation title
                Text(
                  _t(
                    'Delete Book?',
                    'حذف الكتاب؟',
                  ),

                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AdminTheme.textPrimary,
                  ),
                ),

                const SizedBox(height: 12),

                // Confirmation message
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AdminTheme.textSecondary,
                    ),

                    children: [
                      TextSpan(
                        text: _t(
                          'Are you sure you want to delete ',
                          'هل أنت متأكد من حذف الكتاب ',
                        ),
                      ),

                      TextSpan(
                        text: book.title,

                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AdminTheme.textPrimary,
                        ),
                      ),

                      TextSpan(
                        text: _t(
                          ' from your library?',
                          ' من مكتبتك؟',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Delete warning
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: AdminTheme.error.withValues(
                      alpha: 0.06,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),

                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AdminTheme.error,
                        size: 20,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          _t(
                            'This action cannot be undone.',
                            'لا يمكن التراجع عن هذه العملية.',
                          ),

                          style: const TextStyle(
                            fontSize: 12,
                            color: AdminTheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 16),

                // Confirmation actions
                Align(
                  alignment: AlignmentDirectional.centerEnd,

                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,

                    children: [
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },

                        child: Text(
                          _t('Cancel', 'إلغاء'),
                        ),
                      ),

                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop(true);
                        },

                        icon: const Icon(Icons.delete_outline),

                        label: Text(
                          _t('Delete Book', 'حذف الكتاب'),
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.error,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}