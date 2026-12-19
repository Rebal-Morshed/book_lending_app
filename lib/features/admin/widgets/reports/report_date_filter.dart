import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/admin_settings_data.dart';

class ReportDateFilter extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;

  final ValueChanged<DateTimeRange> onDateRangeChanged;
  final VoidCallback onReset;

  const ReportDateFilter({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeChanged,
    required this.onReset,
  });

  // Translate date filter interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Open date range picker
  Future<void> _selectDateRange(
    BuildContext context,
  ) async {
    final now = DateTime.now();

    final result = await showDateRangePicker(
      context: context,

      firstDate: DateTime(2000),

      lastDate: DateTime(
        now.year + 1,
        12,
        31,
      ),

      initialDateRange: DateTimeRange(
        start: startDate,
        end: endDate,
      ),

      textDirection: AdminSettingsData.instance.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,

      helpText: _t(
        'Select Report Period',
        'اختر الفترة الزمنية للتقرير',
      ),

      cancelText: _t('Cancel', 'إلغاء'),
      confirmText: _t('Confirm', 'تأكيد'),
      saveText: _t('Save', 'حفظ'),

      fieldStartLabelText: _t(
        'Start Date',
        'تاريخ البداية',
      ),

      fieldEndLabelText: _t(
        'End Date',
        'تاريخ النهاية',
      ),

      errorFormatText: _t(
        'Enter a valid date',
        'أدخل تاريخاً صالحاً',
      ),

      errorInvalidText: _t(
        'Date is outside the allowed range',
        'التاريخ خارج النطاق المسموح',
      ),

      errorInvalidRangeText: _t(
        'Invalid date range',
        'الفترة الزمنية غير صالحة',
      ),
    );

    if (result != null && context.mounted) {
      onDateRangeChanged(result);
    }
  }

  // Format selected date
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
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
          // Date filter header
          Text(
            _t(
              'Report Period',
              'الفترة الزمنية للتقرير',
            ),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _t(
              'Select a date range to filter report data.',
              'اختر فترة زمنية لتصفية بيانات التقرير.',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 20),

          // Responsive date selection
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop =
                  constraints.maxWidth >= 600;

              return Wrap(
                spacing: 12,
                runSpacing: 12,

                crossAxisAlignment:
                    WrapCrossAlignment.center,

                children: [
                  SizedBox(
                    width: isDesktop
                        ? 200
                        : constraints.maxWidth,

                    child: _buildDateField(
                      context: context,
                      label: _t('From', 'من'),
                      date: startDate,
                    ),
                  ),

                  SizedBox(
                    width: isDesktop
                        ? 200
                        : constraints.maxWidth,

                    child: _buildDateField(
                      context: context,
                      label: _t('To', 'إلى'),
                      date: endDate,
                    ),
                  ),

                  OutlinedButton.icon(
                    onPressed: onReset,

                    icon: const Icon(
                      Icons.restart_alt_rounded,
                      size: 18,
                    ),

                    label: Text(
                      _t(
                        'Reset Period',
                        'إعادة ضبط الفترة',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // Reusable date selection field
  Widget _buildDateField({
    required BuildContext context,
    required String label,
    required DateTime date,
  }) {
    return InkWell(
      onTap: () {
        _selectDateRange(context);
      },

      borderRadius: BorderRadius.circular(8),

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: AdminTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AdminTheme.border,
          ),
        ),

        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 20,
              color: AdminTheme.primary,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AdminTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    _formatDate(date),
                    textDirection: TextDirection.ltr,

                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}