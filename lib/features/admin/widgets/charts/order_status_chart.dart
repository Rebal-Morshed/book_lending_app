
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/admin_settings_data.dart';

class OrderStatusChart extends StatelessWidget {
  final int preparing;
  final int sent;
  final int received;
  final int returned;

  const OrderStatusChart({
    super.key,
    required this.preparing,
    required this.sent,
    required this.received,
    required this.returned,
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
    final int total =
        preparing + sent + received + returned;

    return Container(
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
          // Chart title
          Text(
            _t(
              'Order Status',
              'حالات الطلبات',
            ),

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 6),

          // Chart description
          Text(
            _t(
              'Orders grouped by status',
              'توزيع الطلبات حسب الحالة',
            ),

            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Donut chart
          Center(
            child: SizedBox(
              width: 160,
              height: 160,

              child: Stack(
                alignment: Alignment.center,

                children: [
                  CustomPaint(
                    size: const Size(160, 160),

                    painter: OrderStatusPainter(
                      values: [
                        preparing,
                        sent,
                        received,
                        returned,
                      ],

                      colors: const [
                        AdminTheme.warning,
                        AdminTheme.info,
                        AdminTheme.success,
                        AdminTheme.textSecondary,
                      ],
                    ),
                  ),

                  // Total orders in chart center
                  Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Text(
                        total.toString(),

                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AdminTheme.textPrimary,
                        ),
                      ),

                      Text(
                        _t(
                          'Total Orders',
                          'إجمالي الطلبات',
                        ),

                        style: const TextStyle(
                          fontSize: 11,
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

          // Preparing orders
          _buildLegendItem(
            label: _t(
              'Preparing',
              'قيد التجهيز',
            ),
            value: preparing,
            color: AdminTheme.warning,
            total: total,
          ),

          const SizedBox(height: 12),

          // Sent orders
          _buildLegendItem(
            label: _t(
              'Sent',
              'تم الإرسال',
            ),
            value: sent,
            color: AdminTheme.info,
            total: total,
          ),

          const SizedBox(height: 12),

          // Received orders
          _buildLegendItem(
            label: _t(
              'Received',
              'تم الاستلام',
            ),
            value: received,
            color: AdminTheme.success,
            total: total,
          ),

          const SizedBox(height: 12),

          // Returned orders
          _buildLegendItem(
            label: _t(
              'Returned',
              'تم الإرجاع',
            ),
            value: returned,
            color: AdminTheme.textSecondary,
            total: total,
          ),
        ],
      ),
    );
  }

  // Reusable chart legend
  Widget _buildLegendItem({
    required String label,
    required int value,
    required Color color,
    required int total,
  }) {
    final double percentage =
        total == 0 ? 0 : (value / total) * 100;

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,

          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            label,

            style: const TextStyle(
              fontSize: 13,
              color: AdminTheme.textSecondary,
            ),
          ),
        ),

        // Preserve numeric direction in both languages
        Text(
          '$value (${percentage.toStringAsFixed(1)}%)',

          textDirection: TextDirection.ltr,

          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

// Custom donut chart painter
class OrderStatusPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;

  const OrderStatusPainter({
    required this.values,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final int total = values.fold<int>(
      0,
      (sum, value) => sum + value,
    );

    const double strokeWidth = 18;

    final Offset center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final double radius =
        math.min(size.width, size.height) / 2 -
            strokeWidth / 2;

    final Rect rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    // Background circle
    final Paint backgroundPaint = Paint()
      ..color = AdminTheme.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(
      center,
      radius,
      backgroundPaint,
    );

    // Prevent division by zero
    if (total == 0) return;

    // Start drawing from the top
    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final double sweepAngle =
          (values[i] / total) * 2 * math.pi;

      final Paint paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;

      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(
    covariant OrderStatusPainter oldDelegate,
  ) {
    return true;
  }
}
