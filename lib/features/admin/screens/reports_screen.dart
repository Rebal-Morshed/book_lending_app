import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/order_model.dart';
import '../data/reports_mock_data.dart';
import '../data/admin_settings_data.dart';

import '../widgets/stat_card.dart';
import '../widgets/charts/order_status_chart.dart';

import '../widgets/reports/report_date_filter.dart';
import '../widgets/reports/borrowing_activity_chart.dart';
import '../widgets/reports/payment_distribution_chart.dart';
import '../widgets/reports/financial_activity_chart.dart';

// Available report types
enum ReportType {
  borrowing,
  financial,
}

class ReportsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ReportsScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<ReportsScreen> createState() =>
      _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // Translate reports interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Currently selected report
  ReportType _selectedReport = ReportType.borrowing;

  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _setDefaultPeriod();
  }

  // Set current month as default report period
  void _setDefaultPeriod() {
    final now = DateTime.now();

    _startDate = DateTime(
      now.year,
      now.month,
      1,
    );

    _endDate = DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  // Reset report period
  void _resetPeriod() {
    setState(() {
      _setDefaultPeriod();
    });
  }

  // Get orders within selected period
  List<OrderModel> get _filteredOrders {
    return ReportsMockData.getOrdersByDate(
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders;

    final activity = ReportsMockData.activityPoints(
      orders: orders,
      startDate: _startDate,
      endDate: _endDate,
    );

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

          // Report type selector
          _buildReportSelector(),

          const SizedBox(height: 24),

          // Date range filter
          ReportDateFilter(
            startDate: _startDate,
            endDate: _endDate,

            onDateRangeChanged: (range) {
              setState(() {
                _startDate = range.start;
                _endDate = range.end;
              });
            },

            onReset: _resetPeriod,
          ),

          const SizedBox(height: 24),

          // Selected report
          if (orders.isEmpty)
            _buildEmptyState()
          else if (_selectedReport ==
              ReportType.borrowing)
            _buildBorrowingReport(
              orders,
              activity,
            )
          else
            _buildFinancialReport(
              orders,
              activity,
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Reports page header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(
            'Reports & Analytics',
            'التقارير والإحصائيات',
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
            'Analyze library performance and payment activity.',
            'تحليل أداء المكتبة والنشاط المالي.',
          ),
          style: const TextStyle(
            fontSize: 14,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Borrowing and financial report selector
  Widget _buildReportSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildReportButton(
          type: ReportType.borrowing,

          label: _t(
            'Borrowing Report',
            'تقرير الاستعارة',
          ),

          icon: Icons.menu_book_outlined,
        ),

        _buildReportButton(
          type: ReportType.financial,

          label: _t(
            'Financial Report',
            'التقرير المالي',
          ),

          icon: Icons.payments_outlined,
        ),
      ],
    );
  }

  // Reusable report selection button
  Widget _buildReportButton({
    required ReportType type,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedReport == type;

    return ElevatedButton.icon(
      onPressed: () {
        setState(() {
          _selectedReport = type;
        });
      },

      icon: Icon(
        icon,
        size: 20,
      ),

      label: Text(label),

      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? AdminTheme.primary
            : AdminTheme.surface,

        foregroundColor: isSelected
            ? Colors.white
            : AdminTheme.textSecondary,

        elevation: 0,

        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),

        side: BorderSide(
          color: isSelected
              ? AdminTheme.primary
              : AdminTheme.border,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  // Borrowing report content
  Widget _buildBorrowingReport(
    List<OrderModel> orders,
    List<ReportActivityPoint> activity,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Borrowing statistics
        _buildStatisticsGrid([
          StatCard(
            title: _t(
              'Total Orders',
              'إجمالي الطلبات',
            ),

            value: orders.length.toString(),

            subtitle: _t(
              'Orders in selected period',
              'الطلبات خلال الفترة المحددة',
            ),

            icon: Icons.receipt_long_outlined,
            color: AdminTheme.primary,
          ),

          StatCard(
            title: _t(
              'Requested Books',
              'الكتب المطلوبة',
            ),

            value: ReportsMockData.totalBooks(
              orders,
            ).toString(),

            subtitle: _t(
              'Total requested copies',
              'إجمالي النسخ المطلوبة',
            ),

            icon: Icons.menu_book_outlined,
            color: AdminTheme.info,
          ),

          StatCard(
            title: _t(
              'Active Orders',
              'الطلبات النشطة',
            ),

            value: ReportsMockData.activeOrders(
              orders,
            ).toString(),

            subtitle: _t(
              'Orders not yet returned',
              'الطلبات التي لم يتم إرجاعها',
            ),

            icon: Icons.local_shipping_outlined,
            color: AdminTheme.warning,
          ),

          StatCard(
            title: _t(
              'Returned Books',
              'الكتب المعادة',
            ),

            value: ReportsMockData.returnedBooks(
              orders,
            ).toString(),

            subtitle: _t(
              'Copies from returned orders',
              'النسخ ضمن الطلبات المعادة',
            ),

            icon: Icons.assignment_return_outlined,
            color: AdminTheme.success,
          ),
        ]),

        const SizedBox(height: 24),

        // Borrowing activity chart
        BorrowingActivityChart(
          points: activity,
        ),

        const SizedBox(height: 24),

        // Order status and most requested books
        _buildResponsivePanels(
          first: OrderStatusChart(
            preparing: ReportsMockData.countByStatus(
              orders,
              OrderStatus.preparing,
            ),

            sent: ReportsMockData.countByStatus(
              orders,
              OrderStatus.sent,
            ),

            received: ReportsMockData.countByStatus(
              orders,
              OrderStatus.received,
            ),

            returned: ReportsMockData.countByStatus(
              orders,
              OrderStatus.returned,
            ),
          ),

          second: _buildTopBooks(orders),
        ),

        const SizedBox(height: 16),

        // Report status clarification
        Text(
          _t(
            'Order statuses reflect the current status of '
            'orders created within the selected period.',

            'تعكس حالات الطلبات الحالة الحالية للطلبات '
            'التي تم إنشاؤها خلال الفترة المحددة.',
          ),

          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Financial report content
  Widget _buildFinancialReport(
    List<OrderModel> orders,
    List<ReportActivityPoint> activity,
  ) {
    final total =
        ReportsMockData.totalAmount(orders);

    final collected =
        ReportsMockData.collectedAmount(orders);

    final outstanding =
        ReportsMockData.outstandingAmount(orders);

    final rate =
        ReportsMockData.collectionRate(orders);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Financial statistics
        _buildStatisticsGrid([
          StatCard(
            title: _t(
              'Total Amount',
              'المبلغ الإجمالي',
            ),

            value: total.toStringAsFixed(2),

            subtitle: _t(
              'Selected order amounts',
              'مبالغ الطلبات ضمن الفترة المحددة',
            ),

            icon: Icons.account_balance_wallet_outlined,
            color: AdminTheme.primary,
          ),

          StatCard(
            title: _t(
              'Collected Amount',
              'المبلغ المحصل',
            ),

            value: collected.toStringAsFixed(2),

            subtitle: _t(
              'Currently paid amounts',
              'المبالغ المدفوعة حالياً',
            ),

            icon: Icons.check_circle_outline,
            color: AdminTheme.success,
          ),

          StatCard(
            title: _t(
              'Outstanding Amount',
              'المبلغ المستحق',
            ),

            value: outstanding.toStringAsFixed(2),

            subtitle: _t(
              'Currently unpaid amounts',
              'المبالغ غير المدفوعة حالياً',
            ),

            icon: Icons.schedule_outlined,
            color: AdminTheme.warning,
          ),

          StatCard(
            title: _t(
              'Collection Rate',
              'نسبة التحصيل',
            ),

            value: '${rate.toStringAsFixed(1)}%',

            subtitle: _t(
              'Percentage of amount collected',
              'النسبة المئوية للمبلغ المحصل',
            ),

            icon: Icons.trending_up_rounded,
            color: AdminTheme.info,
          ),
        ]),

        const SizedBox(height: 16),

        // Financial report date clarification
        Text(
          _t(
            'Amounts are grouped by order creation date '
            'and reflect the current payment status.',

            'يتم تجميع المبالغ حسب تاريخ إنشاء الطلبات، '
            'وتعكس حالة الدفع الحالية.',
          ),

          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 24),

        // Payment distribution and financial activity
        _buildResponsivePanels(
          first: PaymentDistributionChart(
            collected: collected,
            outstanding: outstanding,

            paidOrders:
                ReportsMockData.paidOrders(orders),

            unpaidOrders:
                ReportsMockData.unpaidOrders(orders),
          ),

          second: FinancialActivityChart(
            points: activity,
          ),
        ),
      ],
    );
  }

  // Responsive report panels
  Widget _buildResponsivePanels({
    required Widget first,
    required Widget second,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 850) {
          return Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: first,
              ),

              const SizedBox(width: 16),

              Expanded(
                flex: 3,
                child: second,
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            first,

            const SizedBox(height: 16),

            second,
          ],
        );
      },
    );
  }

  // Responsive statistics grid
  Widget _buildStatisticsGrid(
    List<Widget> cards,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        const spacing = 16.0;

        final columns = width >= 1000
            ? 4
            : width >= 500
                ? 2
                : 1;

        final cardWidth =
            (width - spacing * (columns - 1)) /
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

  // Most requested books
  Widget _buildTopBooks(
    List<OrderModel> orders,
  ) {
    final books =
        ReportsMockData.mostRequestedBooks(orders);

    final maxQuantity =
        books.isEmpty ? 1 : books.first.quantity;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: _panelDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(
            _t(
              'Most Requested Books',
              'الكتب الأكثر طلباً',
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
              'Top 5 books by requested quantity.',
              'أكثر 5 كتب طلباً حسب عدد النسخ المطلوبة.',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          if (books.isEmpty)
            Text(
              _t(
                'No book statistics available.',
                'لا توجد إحصائيات متاحة للكتب.',
              ),
            )
          else
            for (final book in books) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          book.authorName,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Text(
                    _t(
                      '${book.quantity} copies',
                      '${book.quantity} نسخة',
                    ),

                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AdminTheme.primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              ClipRRect(
                borderRadius: BorderRadius.circular(6),

                child: LinearProgressIndicator(
                  value: maxQuantity == 0
                      ? 0
                      : book.quantity / maxQuantity,

                  minHeight: 8,

                  backgroundColor: AdminTheme.border,

                  valueColor:
                      const AlwaysStoppedAnimation<Color>(
                    AdminTheme.primary,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
        ],
      ),
    );
  }

  // Shared report panel decoration
  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: AdminTheme.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: AdminTheme.border,
      ),
    );
  }

  // Empty report state
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),

      decoration: _panelDecoration(),

      child: Column(
        children: [
          const Icon(
            Icons.bar_chart_rounded,
            size: 56,
            color: AdminTheme.textSecondary,
          ),

          const SizedBox(height: 16),

          Text(
            _t(
              'No Report Data',
              'لا توجد بيانات للتقرير',
            ),

            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _t(
              'No orders were found in the selected period. '
              'Try choosing a different date range.',

              'لم يتم العثور على طلبات خلال الفترة المحددة. '
              'جرّب اختيار فترة زمنية أخرى.',
            ),

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}