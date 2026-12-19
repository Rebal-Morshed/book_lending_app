import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

class PaymentsToolbar extends StatelessWidget {
  final PaymentStatus? selectedStatus;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<PaymentStatus?> onStatusChanged;
  final VoidCallback onReset;

  const PaymentsToolbar({
    super.key,
    required this.selectedStatus,
    required this.onSearchChanged,
    required this.onStatusChanged,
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
        final isDesktop = constraints.maxWidth >= 650;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Search payment records
            SizedBox(
              width: isDesktop ? 320 : constraints.maxWidth,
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

            // Payment status filter
            SizedBox(
              width: isDesktop ? 220 : constraints.maxWidth,
              child: DropdownButtonFormField<PaymentStatus>(
                initialValue: selectedStatus,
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
                    (status) => DropdownMenuItem<PaymentStatus>(
                      value: status,
                      child: Text(
                        StatusBadge.paymentLabel(status),
                      ),
                    ),
                  ),
                ],
                onChanged: onStatusChanged,
              ),
            ),

            // Reset search and filters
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