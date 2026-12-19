import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/reports_mock_data.dart';
import '../../data/admin_settings_data.dart';

class BorrowingActivityChart extends StatelessWidget {
  final List<ReportActivityPoint> points;

  const BorrowingActivityChart({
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
    final totalOrders = points.fold<int>(
      0,
      (total, point) => total + point.ordersCount,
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
              'Borrowing Activity',
              'نشاط الاستعارة',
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
              'Borrowing requests during the selected period.',
              'طلبات الاستعارة خلال الفترة المحددة.',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Total requests
          Text(
            _t(
              '$totalOrders requests',
              'عدد الطلبات: $totalOrders',
            ),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AdminTheme.primary,
            ),
          ),

          const SizedBox(height: 24),

          // Activity chart
          LayoutBuilder(
            builder: (context, constraints) {
              final chartWidth = math.max(
                constraints.maxWidth,
                math.max(
                  240.0,
                  points.length * 12.0,
                ),
              );

              return Directionality(
                textDirection: TextDirection.ltr,

                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: CustomPaint(
                    size: Size(chartWidth, 240),
                    painter: BorrowingActivityPainter(
                      points: points,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Custom borrowing activity painter
class BorrowingActivityPainter extends CustomPainter {
  final List<ReportActivityPoint> points;

  const BorrowingActivityPainter({
    required this.points,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const left = 42.0;
    const top = 12.0;
    const right = 28.0;
    const bottom = 32.0;

    final chartWidth =
        size.width - left - right;

    final chartHeight =
        size.height - top - bottom;

    if (chartWidth <= 0 || chartHeight <= 0) {
      return;
    }

    final maxValue = points.fold<int>(
      0,
      (maximum, point) =>
          math.max(maximum, point.ordersCount),
    );

    final step = math.max(
      1,
      (maxValue / 4).ceil(),
    );

    final maxY = step * 4;

    final gridPaint = Paint()
      ..color = AdminTheme.border
      ..strokeWidth = 1;

    // Draw horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = top + chartHeight -
          (i / 4) * chartHeight;

      canvas.drawLine(
        Offset(left, y),
        Offset(left + chartWidth, y),
        gridPaint,
      );

      _drawText(
        canvas,
        '${step * i}',
        Offset(left - 8, y - 6),
        alignRight: true,
      );
    }

    // Calculate chart coordinates
    final offsets = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? left + chartWidth / 2
          : left +
              (i / (points.length - 1)) * chartWidth;

      final y = top + chartHeight -
          (points[i].ordersCount / maxY) *
              chartHeight;

      offsets.add(Offset(x, y));
    }

    // Build chart line
    final linePath = Path()
      ..moveTo(
        offsets.first.dx,
        offsets.first.dy,
      );

    for (final offset in offsets.skip(1)) {
      linePath.lineTo(
        offset.dx,
        offset.dy,
      );
    }

    // Fill area below chart line
    final areaPath = Path.from(linePath)
      ..lineTo(
        offsets.last.dx,
        top + chartHeight,
      )
      ..lineTo(
        offsets.first.dx,
        top + chartHeight,
      )
      ..close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..color = AdminTheme.primary
            .withValues(alpha: 0.10),
    );

    // Draw activity line
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AdminTheme.primary
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Draw activity points
    if (points.length <= 31) {
      for (final offset in offsets) {
        canvas.drawCircle(
          offset,
          3,
          Paint()..color = AdminTheme.primary,
        );

        canvas.drawCircle(
          offset,
          1.5,
          Paint()..color = Colors.white,
        );
      }
    }

    // Avoid overlapping date labels
    final labelStep = math.max(
      1,
      (points.length / math.max(
        1,
        (chartWidth / 75).floor(),
      )).ceil(),
    );

    for (int i = 0; i < points.length; i++) {
      final isLast = i == points.length - 1;

      if (!isLast && i % labelStep != 0) {
        continue;
      }

      // Leave enough space for the final label
      if (!isLast &&
          offsets.last.dx - offsets[i].dx < 55) {
        continue;
      }

      _drawText(
        canvas,
        points[i].label,
        Offset(
          offsets[i].dx,
          top + chartHeight + 12,
        ),
        centered: true,
      );
    }
  }

  // Draw axis labels
  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    bool centered = false,
    bool alignRight = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 10,
          color: AdminTheme.textSecondary,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    double x = offset.dx;

    if (centered) {
      x -= painter.width / 2;
    } else if (alignRight) {
      x -= painter.width;
    }

    painter.paint(
      canvas,
      Offset(x, offset.dy),
    );

    painter.dispose();
  }

  @override
  bool shouldRepaint(
    covariant BorrowingActivityPainter oldDelegate,
  ) {
    return true;
  }
}