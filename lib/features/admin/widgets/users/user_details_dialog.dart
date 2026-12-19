import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/user_model.dart';
import '../../data/admin_settings_data.dart';

import 'borrowing_history_table.dart';

class UserDetailsDialog extends StatelessWidget {
  final AdminUserModel user;

  const UserDetailsDialog({
    super.key,
    required this.user,
  });

  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Format next return date
  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AdminSettingsData.instance.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,

      child: Dialog(
        backgroundColor: AdminTheme.surface,

        insetPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 24,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1050,
          ),

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Dialog header
                _buildHeader(context),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // User profile
                _buildUserProfile(),

                const SizedBox(height: 24),

                // Borrowing statistics
                _buildStatistics(),

                const SizedBox(height: 24),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // Currently borrowed books
                Text(
                  _t(
                    'Currently Borrowed Books',
                    'الكتب المستعارة حالياً',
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
                    'Books currently loaned out to this user.',
                    'الكتب التي لم يقم المستخدم بإرجاعها بعد.',
                  ),

                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 16),

                BorrowingHistoryTable(
                  records: user.activeBorrowings,
                  showReturnDate: false,
                ),

                const SizedBox(height: 28),
                const Divider(color: AdminTheme.border),
                const SizedBox(height: 24),

                // Complete borrowing history
                Text(
                  _t(
                    'Borrowing History',
                    'سجل الاستعارة',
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
                    'All current and previous borrowing requests.',
                    'جميع طلبات الاستعارة الحالية والسابقة.',
                  ),

                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 16),

                BorrowingHistoryTable(
                  records: user.borrowingHistory,
                ),

                const SizedBox(height: 16),

                // Mock data clarification
                Text(
                  _t(
                     'Due dates are estimated for demonstration. '
                     'Actual return dates are not available yet.',

                     'مواعيد الإرجاع تقديرية لأغراض التجربة. '
                     'تواريخ الإرجاع الفعلية غير متاحة حالياً.',
                  ),

                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                // Dialog actions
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

  // Dialog title and close button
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
            Icons.person_outline_rounded,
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
                _t('User Details', 'تفاصيل المستخدم'),

                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                _t(
                  'User information and borrowing records',
                  'معلومات المستخدم وسجلات الاستعارة',
                ),

                style: const TextStyle(
                  fontSize: 12,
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

          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }

  // User identity
  Widget _buildUserProfile() {
    final name = user.name.trim();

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
          radius: 30,

          backgroundColor: AdminTheme.primary
              .withValues(alpha: 0.10),

          child: Text(
            initials,

            style: const TextStyle(
              fontSize: 20,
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
                user.name,

                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'USR-${user.id.toString().padLeft(3, '0')}',
                textDirection: TextDirection.ltr,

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

  // Responsive borrowing statistics
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns = constraints.maxWidth >= 750
            ? 4
            : constraints.maxWidth >= 350
                ? 2
                : 1;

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
                label: _t('Borrowed Books', 'الكتب المستعارة'),
                value: user.borrowedBooksCount.toString(),
                icon: Icons.menu_book_outlined,
                color: AdminTheme.primary,
              ),
            ),

            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t('Returned Books', 'الكتب المعادة'),
                value: user.returnedBooksCount.toString(),
                icon: Icons.assignment_return_outlined,
                color: AdminTheme.success,
              ),
            ),

            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t('Overdue Books', 'الكتب المتأخرة'),
                value: user.overdueBooksCount.toString(),
                icon: Icons.warning_amber_rounded,
                color: AdminTheme.error,
              ),
            ),

            SizedBox(
              width: width,

              child: _buildInfoCard(
                label: _t('Next Due Date', 'أقرب موعد إرجاع'),
                value: _formatDate(user.nextReturnDate),
                icon: Icons.calendar_today_outlined,

                color: user.hasOverdueBooks
                    ? AdminTheme.error
                    : AdminTheme.info,
              ),
            ),
          ],
        );
      },
    );
  }

  // Reusable user information card
  Widget _buildInfoCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AdminTheme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminTheme.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),

          const SizedBox(height: 12),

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
            textDirection: TextDirection.ltr,

            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}