import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class OrdersToolbar extends StatelessWidget {
  final OrderStatus? selectedStatus;
  final PaymentStatus? selectedPaymentStatus;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<OrderStatus?> onStatusChanged;
  final ValueChanged<PaymentStatus?> onPaymentChanged;
  final VoidCallback onReset;

  const OrdersToolbar({
    super.key,
    required this.selectedStatus,
    required this.selectedPaymentStatus,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onPaymentChanged,
    required this.onReset,
  });

  // Translate toolbar interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop =
            constraints.maxWidth >= 850;

        return Wrap(
          spacing: 12,
          runSpacing: 12,

          crossAxisAlignment:
              WrapCrossAlignment.center,

          children: [
            // Search orders
            SizedBox(
              width: isDesktop
                  ? 300
                  : constraints.maxWidth,

              child: TextFormField(
                onChanged: onSearchChanged,

                decoration: _inputDecoration(
                  hint: _t(
                    'Search orders or borrowers...',
                    'البحث عن طلبات أو مستعيرين...',
                  ),

                  icon: Icons.search_rounded,
                ),
              ),
            ),

            // Order status filter
            SizedBox(
              width: isDesktop
                  ? 200
                  : constraints.maxWidth,

              child: DropdownButtonFormField<OrderStatus>(
                initialValue: selectedStatus,
                isExpanded: true,

                decoration: _inputDecoration(
                  hint: _t(
                    'All Order Statuses',
                    'جميع حالات الطلبات',
                  ),

                  icon: Icons.local_shipping_outlined,
                ),

                items: [
                  DropdownMenuItem<OrderStatus>(
                    value: null,

                    child: Text(
                      _t(
                        'All Order Statuses',
                        'جميع حالات الطلبات',
                      ),
                    ),
                  ),

                  ...OrderStatus.values.map(
                    (status) => DropdownMenuItem<OrderStatus>(
                      value: status,

                      child: Text(
                        StatusBadge.orderLabel(status),
                      ),
                    ),
                  ),
                ],

                onChanged: onStatusChanged,
              ),
            ),

            // Payment status filter
            SizedBox(
              width: isDesktop
                  ? 200
                  : constraints.maxWidth,

              child: DropdownButtonFormField<PaymentStatus>(
                initialValue: selectedPaymentStatus,
                isExpanded: true,

                decoration: _inputDecoration(
                  hint: _t(
                    'All Payments',
                    'جميع حالات الدفع',
                  ),

                  icon: Icons.payments_outlined,
                ),

                items: [
                  DropdownMenuItem<PaymentStatus>(
                    value: null,

                    child: Text(
                      _t(
                        'All Payments',
                        'جميع حالات الدفع',
                      ),
                    ),
                  ),

                  ...PaymentStatus.values.map(
                    (status) =>
                        DropdownMenuItem<PaymentStatus>(
                      value: status,

                      child: Text(
                        StatusBadge.paymentLabel(status),
                      ),
                    ),
                  ),
                ],

                onChanged: onPaymentChanged,
              ),
            ),

            // Reset all filters
            IconButton(
              onPressed: onReset,

              tooltip: _t(
                'Reset filters',
                'إعادة ضبط الفلاتر',
              ),

              icon: const Icon(
                Icons.restart_alt_rounded,
                color: AdminTheme.primary,
              ),
            ),
          ],
        );
      },
    );
  }

  // Shared input decoration
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(
        fontSize: 13,
        color: AdminTheme.textSecondary,
      ),

      prefixIcon: Icon(
        icon,
        size: 20,
        color: AdminTheme.primary,
      ),

      filled: true,
      fillColor: AdminTheme.surface,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.border,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.primary,
        ),
      ),
    );
  }
}