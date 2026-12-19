import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/admin_settings_data.dart';

class PaymentDistributionChart extends StatelessWidget {
  final double collected;
  final double outstanding;
  final int paidOrders;
  final int unpaidOrders;

  const PaymentDistributionChart({
    super.key,
    required this.collected,
    required this.outstanding,
    required this.paidOrders,
    required this.unpaidOrders,
  });

  // Translate chart interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  double get _total => collected + outstanding;

  double get _rate {
    return _total == 0
        ? 0
        : collected / _total * 100;
  }

  @override
  Widget build(BuildContext context) {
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
              'Payment Distribution',
              'توزيع الدفعات',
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
              'Collected and outstanding order amounts.',
              'مبالغ الطلبات المحصلة والمستحقة.',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Payment donut chart
          Center(
            child: SizedBox(
              width: 160,
              height: 160,

              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(160, 160),
                    painter: PaymentDistributionPainter(
                      collected: collected,
                      outstanding: outstanding,
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_rate.toStringAsFixed(1)}%',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: AdminTheme.textPrimary,
                        ),
                      ),

                      Text(
                        _t(
                          'Collected',
                          'تم التحصيل',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Payment chart legend
          _buildLegend(
            label: _t('Paid', 'مدفوع'),
            amount: collected,
            count: paidOrders,
            color: AdminTheme.success,
          ),

          const SizedBox(height: 16),

          _buildLegend(
            label: _t('Unpaid', 'غير مدفوع'),
            amount: outstanding,
            count: unpaidOrders,
            color: AdminTheme.warning,
          ),

          const SizedBox(height: 16),
          const Divider(color: AdminTheme.border),
          const SizedBox(height: 12),

          // Total amount
          Row(
            children: [
              Expanded(
                child: Text(
                  _t(
                    'Total Amount',
                    'المبلغ الإجمالي',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textPrimary,
                  ),
                ),
              ),

              Text(
                _total.toStringAsFixed(2),
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Reusable legend row
  Widget _buildLegend({
    required String label,
    required double amount,
    required int count,
    required Color color,
  }) {
    final percentage = _total == 0
        ? 0.0
        : amount / _total * 100;

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                _t(
                  '$count orders',
                  'عدد الطلبات: $count',
                ),
                style: const TextStyle(
                  fontSize: 11,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount.toStringAsFixed(2),
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              '${percentage.toStringAsFixed(1)}%',
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 11,
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Custom payment donut painter
class PaymentDistributionPainter extends CustomPainter {
  final double collected;
  final double outstanding;

  const PaymentDistributionPainter({
    required this.collected,
    required this.outstanding,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = collected + outstanding;

    const strokeWidth = 18.0;

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius =
        math.min(size.width, size.height) / 2 -
            strokeWidth / 2;

    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    // Background circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AdminTheme.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (total <= 0) return;

    final collectedAngle =
        collected / total * 2 * math.pi;

    final outstandingAngle =
        outstanding / total * 2 * math.pi;

    const startAngle = -math.pi / 2;

    // Collected payment segment
    if (collected > 0) {
      canvas.drawArc(
        rect,
        startAngle,
        collectedAngle,
        false,
        Paint()
          ..color = AdminTheme.success
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }

    // Outstanding payment segment
    if (outstanding > 0) {
      canvas.drawArc(
        rect,
        startAngle + collectedAngle,
        outstandingAngle,
        false,
        Paint()
          ..color = AdminTheme.warning
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant PaymentDistributionPainter oldDelegate,
  ) {
    return collected != oldDelegate.collected ||
        outstanding != oldDelegate.outstanding;
  }
}