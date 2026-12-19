
import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/admin_page.dart';

import '../data/dashboard_mock_data.dart';
import '../data/admin_settings_data.dart';

import '../widgets/stat_card.dart';
import '../widgets/charts/borrowing_chart.dart';
import '../widgets/charts/order_status_chart.dart';
import '../widgets/recent_orders_table.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<AdminPage> onNavigate;

  const DashboardScreen({
    super.key,
    required this.onNavigate,
  });

  // Translate dashboard interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Dashboard welcome section
          _buildWelcomeSection(),

          const SizedBox(height: 32),

          // Statistics section
          _buildStatistics(),

          const SizedBox(height: 32),

          // Analytics section
          Text(
            _t(
              'Library Analytics',
              'إحصائيات المكتبة',
            ),

            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          // Dashboard charts
          _buildCharts(),

          const SizedBox(height: 32),

          // Recent borrowing orders
          RecentOrdersTable(
            orders: DashboardMockData.recentOrders,

            onViewAll: () {
              onNavigate(AdminPage.orders);
            },
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Dashboard welcome section
  Widget _buildWelcomeSection() {
    return SizedBox(
      width: double.infinity,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            _t(
              'Dashboard Overview',
              'نظرة عامة',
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
              'Manage and monitor your library activity.',
              'إدارة ومراقبة نشاط المكتبة.',
            ),

            style: const TextStyle(
              fontSize: 14,
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Responsive statistics section
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        const double spacing = 16;

        // Determine number of columns
        final int columns;

        if (width >= 1000) {
          columns = 4;
        } else if (width >= 500) {
          columns = 2;
        } else {
          columns = 1;
        }

        // Calculate individual card width
        final double cardWidth =
            (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: [
            // Total books
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Total Books',
                  'إجمالي الكتب',
                ),

                value:
                    DashboardMockData.totalBooks.toString(),

                subtitle: _t(
                  'Total book titles',
                  'إجمالي عناوين الكتب',
                ),

                icon: Icons.library_books_outlined,
                color: AdminTheme.primary,

                onTap: () => onNavigate(AdminPage.books),
              ),
            ),

            // Active orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Active Orders',
                  'الطلبات النشطة',
                ),

                value:
                    DashboardMockData.activeOrders.toString(),

                subtitle: _t(
                  'Orders in progress',
                  'الطلبات قيد التنفيذ',
                ),

                icon: Icons.receipt_long_outlined,
                color: AdminTheme.info,

                onTap: () => onNavigate(AdminPage.orders),
              ),
            ),

            // Borrowed books
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Borrowed Books',
                  'الكتب المستعارة',
                ),

                value:
                    DashboardMockData.borrowedBooks.toString(),

                subtitle: _t(
                  'Currently borrowed',
                  'النسخ المستعارة حالياً',
                ),

                icon: Icons.menu_book_outlined,
                color: AdminTheme.warning,

                onTap: () => onNavigate(AdminPage.reports),
              ),
            ),

            // Paid orders
            SizedBox(
              width: cardWidth,

              child: StatCard(
                title: _t(
                  'Paid Orders',
                  'الطلبات المدفوعة',
                ),

                value:
                    DashboardMockData.paidOrders.toString(),

                subtitle: _t(
                  'Completed payments',
                  'الدفعات المكتملة',
                ),

                icon: Icons.payments_outlined,
                color: AdminTheme.success,

                onTap: () => onNavigate(AdminPage.payments),
              ),
            ),
          ],
        );
      },
    );
  }

  // Responsive analytics charts
  Widget _buildCharts() {
    final borrowingChart = BorrowingChart(
      data: DashboardMockData.weeklyBorrowing,
    );

    final orderStatusChart = OrderStatusChart(
      preparing: DashboardMockData.preparingOrders,
      sent: DashboardMockData.sentOrders,
      received: DashboardMockData.receivedOrders,
      returned: DashboardMockData.returnedOrders,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Desktop charts layout
        if (constraints.maxWidth >= 750) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Expanded(
                  flex: 3,
                  child: borrowingChart,
                ),

                const SizedBox(width: 16),

                Expanded(
                  flex: 2,
                  child: orderStatusChart,
                ),
              ],
            ),
          );
        }

        // Smaller screens charts layout
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            borrowingChart,

            const SizedBox(height: 16),

            orderStatusChart,
          ],
        );
      },
    );
  }
}
