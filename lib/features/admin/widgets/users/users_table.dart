import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/user_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class UsersTable extends StatelessWidget {
  final List<AdminUserModel> users;
  final Widget toolbar;
  final ValueChanged<AdminUserModel> onViewDetails;

  const UsersTable({
    super.key,
    required this.users,
    required this.toolbar,
    required this.onViewDetails,
  });

  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Format expected return date
  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Generate user initials
  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (name.trim().isEmpty) return '?';

    return parts
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  // Display borrowing status
  Widget _buildStatus(AdminUserModel user) {
    if (user.hasOverdueBooks) {
      return StatusBadge(
        label: _t('Overdue', 'متأخر'),
        color: AdminTheme.error,
      );
    }

    if (user.hasActiveBorrowings) {
      return StatusBadge(
        label: _t('Active', 'استعارة نشطة'),
        color: AdminTheme.success,
      );
    }

    return StatusBadge(
      label: _t('No Active Loans', 'لا توجد استعارات نشطة'),
      color: AdminTheme.textSecondary,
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
        border: Border.all(color: AdminTheme.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Table header
          Text(
            _t('Library Users', 'مستخدمو المكتبة'),

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _t(
              'View users and monitor their borrowing activity.',
              'عرض المستخدمين ومتابعة نشاط الاستعارة.',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          toolbar,

          const SizedBox(height: 24),

          if (users.isEmpty)
            _buildEmptyState()
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),

                    child: DataTable(
                      columnSpacing: 24,
                      horizontalMargin: 16,
                      headingRowHeight: 48,
                      dataRowMinHeight: 72,
                      dataRowMaxHeight: 84,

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
                            _t('User Name', 'اسم المستخدم'),
                          ),
                        ),

                        DataColumn(
                          label: Text(
                            _t('Borrowed Books', 'الكتب المستعارة'),
                          ),
                        ),

                        DataColumn(
                          label: Text(
                            _t('Next Due Date', 'أقرب موعد إرجاع'),
                          ),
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

                      rows: users.map(_buildRow).toList(),
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 20),

          Text(
            _t(
              'Showing ${users.length} users',
              'عدد المستخدمين المعروضين: ${users.length}',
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

  // Build individual user row
  DataRow _buildRow(AdminUserModel user) {
    return DataRow(
      cells: [
        // User name and avatar
        DataCell(
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AdminTheme.primary
                    .withValues(alpha: 0.10),

                child: Text(
                  _initials(user.name),

                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.primary,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                user.name,

                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ],
          ),

          onTap: () => onViewDetails(user),
        ),

        // Currently borrowed books
        DataCell(
          Text(
            user.borrowedBooksCount.toString(),

            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),

        // Earliest expected return date
        DataCell(
          Text(
            _formatDate(user.nextReturnDate),
            textDirection: TextDirection.ltr,

            style: TextStyle(
              color: user.hasOverdueBooks
                  ? AdminTheme.error
                  : AdminTheme.textPrimary,
            ),
          ),
        ),

        // Borrowing status
        DataCell(
          _buildStatus(user),
        ),

        // View user details
        DataCell(
          IconButton(
            tooltip: _t(
              'View User Details',
              'عرض تفاصيل المستخدم',
            ),

            onPressed: () => onViewDetails(user),

            icon: const Icon(
              Icons.visibility_outlined,
              color: AdminTheme.primary,
              size: 21,
            ),
          ),
        ),
      ],
    );
  }

  // Empty users table
  Widget _buildEmptyState() {
    return SizedBox(
      width: double.infinity,

      child: Padding(
        padding: const EdgeInsets.all(40),

        child: Column(
          children: [
            const Icon(
              Icons.people_outline_rounded,
              size: 52,
              color: AdminTheme.textSecondary,
            ),

            const SizedBox(height: 16),

            Text(
              _t('No Users Found', 'لم يتم العثور على مستخدمين'),

              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AdminTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _t(
                'Try changing the search or selected filter.',
                'جرّب تغيير البحث أو الفلتر المحدد.',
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