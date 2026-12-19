import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/reports_mock_data.dart';
import '../../data/admin_settings_data.dart';

class FinancialActivityChart extends StatelessWidget {
  final List<ReportActivityPoint> points;

  const FinancialActivityChart({
    super.key,
    required this.points,
  });

  // Translate chart interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxAmount = points.fold<double>(
      0,
      (maximum, point) =>
          math.max(maximum, point.totalAmount),
    );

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
          // Chart header
          Text(
            _t(
              'Financial Activity',
              'النشاط المالي',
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
              'Order amounts grouped by creation date.',
              'مبالغ الطلبات مجمعة حسب تاريخ إنشائها.',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 20),

          // Chart legend
          Wrap(
            spacing: 20,
            runSpacing: 12,
            children: [
              _buildLegend(
                _t('Paid', 'مدفوع'),
                AdminTheme.success,
              ),

              _buildLegend(
                _t('Outstanding', 'مستحق'),
                AdminTheme.warning,
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (points.isEmpty)
            Center(
              child: Text(
                _t(
                  'No financial data available.',
                  'لا توجد بيانات مالية متاحة.',
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const chartHeight = 190.0;

                final barWidth = math.max(
                  54.0,
                  constraints.maxWidth / points.length,
                );

                return Directionality(
                  textDirection: TextDirection.ltr,

                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,

                      children: [
                        for (final point in points)
                          _buildBar(
                            point: point,
                            maxAmount: maxAmount,
                            chartHeight: chartHeight,
                            width: barWidth,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // Individual stacked payment bar
  Widget _buildBar({
    required ReportActivityPoint point,
    required double maxAmount,
    required double chartHeight,
    required double width,
  }) {
    final paidHeight = maxAmount == 0
        ? 0.0
        : point.collected / maxAmount * chartHeight;

    final unpaidHeight = maxAmount == 0
        ? 0.0
        : point.outstanding / maxAmount * chartHeight;

    return SizedBox(
      width: width,

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Stacked chart bar
          SizedBox(
            height: chartHeight + 24,

            child: Align(
              alignment: Alignment.bottomCenter,

              child: Tooltip(
                message: _t(
                  '${point.label}\n'
                  'Paid: ${point.collected.toStringAsFixed(2)}\n'
                  'Outstanding: '
                  '${point.outstanding.toStringAsFixed(2)}',

                  '${point.label}\n'
                  'المدفوع: ${point.collected.toStringAsFixed(2)}\n'
                  'المستحق: '
                  '${point.outstanding.toStringAsFixed(2)}',
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Display total amount above the bar
                    Text(
                      point.totalAmount.toStringAsFixed(2),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AdminTheme.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    if (point.totalAmount == 0)
                      Container(
                        width: 26,
                        height: 2,
                        color: AdminTheme.border,
                      )
                    else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),

                        child: Column(
                          children: [
                            // Outstanding amount
                            if (unpaidHeight > 0)
                              Container(
                                width: 26,
                                height: unpaidHeight,
                                color: AdminTheme.warning,
                              ),

                            // Collected amount
                            if (paidHeight > 0)
                              Container(
                                width: 26,
                                height: paidHeight,
                                color: AdminTheme.success,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Bar date label
          Text(
            point.label,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Payment chart legend
  Widget _buildLegend(
    String label,
    Color color,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 8),

        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}