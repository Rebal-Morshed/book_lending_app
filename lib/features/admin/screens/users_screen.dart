import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/user_model.dart';
import '../data/users_mock_data.dart';
import '../data/admin_settings_data.dart';

import '../widgets/stat_card.dart';
import '../widgets/users/users_toolbar.dart';
import '../widgets/users/users_table.dart';
import '../widgets/users/user_details_dialog.dart';

class UsersScreen extends StatefulWidget {
  final VoidCallback onBack;

  const UsersScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  // Search and filter state
  String _searchQuery = '';

  UserBorrowingFilter _selectedFilter =
      UserBorrowingFilter.all;

  int _toolbarVersion = 0;

  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Filter visible users
  List<AdminUserModel> _filterUsers(
    List<AdminUserModel> users,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    return users.where(
      (user) {
        final matchesSearch = user.name
            .toLowerCase()
            .contains(query);

        if (!matchesSearch) return false;

        switch (_selectedFilter) {
          case UserBorrowingFilter.all:
            return true;

          case UserBorrowingFilter.active:
            return user.hasActiveBorrowings;

          case UserBorrowingFilter.overdue:
            return user.hasOverdueBooks;

          case UserBorrowingFilter.inactive:
            return !user.hasActiveBorrowings;
        }
      },
    ).toList();
  }

  // Reset search and filters
  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedFilter = UserBorrowingFilter.all;
      _toolbarVersion++;
    });
  }

  // Select filter from statistics
  void _selectStatisticsFilter(
    UserBorrowingFilter filter,
  ) {
    setState(() {
      _searchQuery = '';
      _selectedFilter = filter;
      _toolbarVersion++;
    });
  }

  // Open user borrowing records
  Future<void> _showUserDetails(
    AdminUserModel user,
  ) async {
    await showDialog<void>(
      context: context,

      builder: (context) {
        return UserDetailsDialog(user: user);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read latest shared order data
    final users = UsersMockData.users;

    final filteredUsers = _filterUsers(users);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Back to overview
          TextButton.icon(
            onPressed: widget.onBack,

            icon: const Icon(
              Icons.arrow_back_rounded,
            ),

            label: Text(
              _t(
                'Back to Overview',
                'العودة إلى النظرة العامة',
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Page header
          _buildHeader(),

          const SizedBox(height: 24),

          // User statistics
          _buildStatistics(users),

          const SizedBox(height: 24),

          // Users records
          UsersTable(
            users: filteredUsers,

            onViewDetails: _showUserDetails,

            toolbar: UsersToolbar(
              key: ValueKey(_toolbarVersion),

              selectedFilter: _selectedFilter,

              onSearchChanged: (query) {
                setState(() {
                  _searchQuery = query;
                });
              },

              onFilterChanged: (filter) {
                setState(() {
                  _selectedFilter = filter;
                });
              },

              onReset: _resetFilters,
            ),
          ),

          const SizedBox(height: 12),

          // Temporary data source clarification
          Text(
            _t(
              'Demo data: users are derived from existing orders. '
              'Due dates use a temporary 14-day borrowing period.',

              'بيانات تجريبية: يتم استخراج المستخدمين من الطلبات '
              'الموجودة، ومواعيد الإرجاع تعتمد على مدة مؤقتة قدرها 14 يوماً.',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Users page header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          _t(
            'Users Management',
            'إدارة المستخدمين',
          ),

          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AdminTheme.textPrimary,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          _t(
            'Manage library users and monitor borrowing activity.',
            'إدارة مستخدمي المكتبة ومتابعة نشاط الاستعارة.',
          ),

          style: const TextStyle(
            fontSize: 14,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Responsive user statistics
  Widget _buildStatistics(
    List<AdminUserModel> users,
  ) {
    final activeBorrowers = users.where(
      (user) => user.hasActiveBorrowings,
    ).length;

    final overdueUsers = users.where(
      (user) => user.hasOverdueBooks,
    ).length;

    final borrowedBooks = users.fold<int>(
      0,
      (total, user) => total + user.borrowedBooksCount,
    );

    final cards = [
      StatCard(
        title: _t(
          'Total Users',
          'إجمالي المستخدمين',
        ),

        value: users.length.toString(),

        subtitle: _t(
          'Users with borrowing records',
          'المستخدمون المسجلون في سجلات الاستعارة',
        ),

        icon: Icons.people_outline_rounded,
        color: AdminTheme.primary,

        onTap: () {
          _selectStatisticsFilter(
            UserBorrowingFilter.all,
          );
        },
      ),

      StatCard(
        title: _t(
          'Active Borrowers',
          'المستعيرون النشطون',
        ),

        value: activeBorrowers.toString(),

        subtitle: _t(
          'Users with active loans',
          'المستخدمون الذين لديهم استعارات نشطة',
        ),

        icon: Icons.person_outline_rounded,
        color: AdminTheme.info,

        onTap: () {
          _selectStatisticsFilter(
            UserBorrowingFilter.active,
          );
        },
      ),

      StatCard(
        title: _t(
          'Borrowed Books',
          'الكتب المستعارة',
        ),

        value: borrowedBooks.toString(),

        subtitle: _t(
          'Currently borrowed copies',
          'النسخ المستعارة حالياً',
        ),

        icon: Icons.menu_book_outlined,
        color: AdminTheme.success,
      ),

      StatCard(
        title: _t(
          'Overdue Users',
          'المستخدمون المتأخرون',
        ),

        value: overdueUsers.toString(),

        subtitle: _t(
          'Users with overdue books',
          'المستخدمون المتأخرون عن موعد الإرجاع',
        ),

        icon: Icons.warning_amber_rounded,
        color: AdminTheme.error,

        onTap: () {
          _selectStatisticsFilter(
            UserBorrowingFilter.overdue,
          );
        },
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;

        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 500
                ? 2
                : 1;

        final cardWidth =
            (constraints.maxWidth -
                spacing * (columns - 1)) /
            columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: [
            for (final card in cards)
              SizedBox(
                width: cardWidth,
                child: card,
              ),
          ],
        );
      },
    );
  }
}