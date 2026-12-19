import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/admin_settings_data.dart';

// Available user filters
enum UserBorrowingFilter {
  all,
  active,
  overdue,
  inactive,
}

class UsersToolbar extends StatelessWidget {
  final UserBorrowingFilter selectedFilter;

  final ValueChanged<String> onSearchChanged;

  final ValueChanged<UserBorrowingFilter> onFilterChanged;

  final VoidCallback onReset;

  const UsersToolbar({
    super.key,
    required this.selectedFilter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onReset,
  });

  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Filter display labels
  String _filterLabel(UserBorrowingFilter filter) {
    switch (filter) {
      case UserBorrowingFilter.all:
        return _t('All Users', 'جميع المستخدمين');

      case UserBorrowingFilter.active:
        return _t('Active Borrowers', 'المستعيرون النشطون');

      case UserBorrowingFilter.overdue:
        return _t('Overdue Users', 'المستخدمون المتأخرون');

      case UserBorrowingFilter.inactive:
        return _t('No Active Loans', 'بدون استعارات نشطة');
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 650;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,

          children: [
            // Search users by name
            SizedBox(
              width: isDesktop
                  ? 300
                  : constraints.maxWidth,

              child: TextFormField(
                onChanged: onSearchChanged,

                decoration: _decoration(
                  hint: _t(
                    'Search by user name...',
                    'البحث باسم المستخدم...',
                  ),

                  icon: Icons.search_rounded,
                ),
              ),
            ),

            // Borrowing status filter
            SizedBox(
              width: isDesktop
                  ? 240
                  : constraints.maxWidth,

              child: DropdownButtonFormField<UserBorrowingFilter>(
                initialValue: selectedFilter,
                isExpanded: true,

                decoration: _decoration(
                  hint: _t('Status', 'الحالة'),
                  icon: Icons.filter_list_rounded,
                ),

                items: UserBorrowingFilter.values.map(
                  (filter) {
                    return DropdownMenuItem(
                      value: filter,

                      child: Text(
                        _filterLabel(filter),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ).toList(),

                onChanged: (filter) {
                  if (filter != null) {
                    onFilterChanged(filter);
                  }
                },
              ),
            ),

            // Reset search and filters
            OutlinedButton.icon(
              onPressed: onReset,

              icon: const Icon(
                Icons.restart_alt_rounded,
                size: 18,
              ),

              label: Text(
                _t('Reset Filters', 'إعادة ضبط الفلاتر'),
              ),
            ),
          ],
        );
      },
    );
  }

  // Shared toolbar input decoration
  InputDecoration _decoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: Icon(
        icon,
        color: AdminTheme.textSecondary,
      ),

      filled: true,
      fillColor: AdminTheme.background,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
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
          width: 1.5,
        ),
      ),
    );
  }
}