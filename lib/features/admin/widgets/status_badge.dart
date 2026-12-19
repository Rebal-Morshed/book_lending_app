import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/order_model.dart';
import '../data/admin_settings_data.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
  });

  // Translate order status
  static String orderLabel(OrderStatus status) {
    final settings = AdminSettingsData.instance;

    switch (status) {
      case OrderStatus.preparing:
        return settings.translate(
          status.label,
          'قيد التجهيز',
        );

      case OrderStatus.sent:
        return settings.translate(
          status.label,
          'تم الإرسال',
        );

      case OrderStatus.received:
        return settings.translate(
          status.label,
          'تم الاستلام',
        );

      case OrderStatus.returned:
        return settings.translate(
          status.label,
          'تم الإرجاع',
        );
    }
  }

  // Translate payment status
  static String paymentLabel(PaymentStatus status) {
    final settings = AdminSettingsData.instance;

    switch (status) {
      case PaymentStatus.paid:
        return settings.translate(
          status.label,
          'مدفوع',
        );

      case PaymentStatus.unpaid:
        return settings.translate(
          status.label,
          'غير مدفوع',
        );
    }
  }

  // Create order status badge
  factory StatusBadge.order(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return StatusBadge(
          label: orderLabel(status),
          color: AdminTheme.warning,
        );

      case OrderStatus.sent:
        return StatusBadge(
          label: orderLabel(status),
          color: AdminTheme.info,
        );

      case OrderStatus.received:
        return StatusBadge(
          label: orderLabel(status),
          color: AdminTheme.success,
        );

      case OrderStatus.returned:
        return StatusBadge(
          label: orderLabel(status),
          color: AdminTheme.textSecondary,
        );
    }
  }

  // Create payment status badge
  factory StatusBadge.payment(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return StatusBadge(
          label: paymentLabel(status),
          color: AdminTheme.success,
        );

      case PaymentStatus.unpaid:
        return StatusBadge(
          label: paymentLabel(status),
          color: AdminTheme.warning,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          // Status indicator
          Container(
            width: 7,
            height: 7,

            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 6),

          // Status label
          Text(
            label,

            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}