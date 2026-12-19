
import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../data/admin_settings_data.dart';

class BorrowingChart extends StatelessWidget {
  final Map<String, int> data;

  const BorrowingChart({
    super.key,
    required this.data,
  });

  // Translate chart text
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Translate weekday labels without changing data keys
  String _translateDay(String day) {
    switch (day.toLowerCase()) {
      case 'mon':
      case 'monday':
        return _t(day, 'الاثنين');

      case 'tue':
      case 'tuesday':
        return _t(day, 'الثلاثاء');

      case 'wed':
      case 'wednesday':
        return _t(day, 'الأربعاء');

      case 'thu':
      case 'thursday':
        return _t(day, 'الخميس');

      case 'fri':
      case 'friday':
        return _t(day, 'الجمعة');

      case 'sat':
      case 'saturday':
        return _t(day, 'السبت');

      case 'sun':
      case 'sunday':
        return _t(day, 'الأحد');

      default:
        return day;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate maximum chart value
    final int highestValue = data.values.fold<int>(
      0,
      (highest, value) =>
          value > highest ? value : highest,
    );

    final int maxValue = highestValue == 0
        ? 5
        : ((highestValue / 5).ceil()) * 5;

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

          // Chart description
          Text(
            _t(
              'Books borrowed in the last 7 days',
              'الكتب المستعارة خلال آخر 7 أيام',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Chart content
          SizedBox(
            height: 220,

            child: Row(
              children: [
                // Vertical axis
                SizedBox(
                  width: 30,

                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: List.generate(5, (index) {
                      final value =
                          maxValue * (4 - index) / 4;

                      return Text(
                        value.toStringAsFixed(
                          value == value.roundToDouble()
                              ? 0
                              : 1,
                        ),

                        style: const TextStyle(
                          fontSize: 11,
                          color: AdminTheme.textSecondary,
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(width: 8),

                // Chart bars and grid lines
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,

                          children: List.generate(
                            5,
                            (_) => Container(
                              height: 1,
                              color: AdminTheme.border,
                            ),
                          ),
                        ),
                      ),

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,

                        children: data.entries.map((entry) {
                          return Expanded(
                            child: _buildBar(
                              label: entry.key,
                              value: entry.value,
                              maxValue: maxValue,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Localized horizontal axis labels
          Row(
            children: [
              const SizedBox(width: 38),

              ...data.keys.map(
                (day) => Expanded(
                  child: Tooltip(
                    message: _translateDay(day),

                    child: Text(
                      _translateDay(day),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontSize: 11,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Reusable chart bar
  Widget _buildBar({
    required String label,
    required int value,
    required int maxValue,
  }) {
    final double height =
        (value / maxValue) * 220;

    final translatedLabel = _translateDay(label);

    return Tooltip(
      message: _t(
        '$translatedLabel: $value borrowed books',
        '$translatedLabel: عدد الكتب المستعارة $value',
      ),

      child: Center(
        child: Align(
          alignment: Alignment.bottomCenter,

          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),

            width: 26,
            height: height,

            margin: const EdgeInsets.symmetric(
              horizontal: 4,
            ),

            decoration: const BoxDecoration(
              color: AdminTheme.primary,

              borderRadius: BorderRadius.vertical(
                top: Radius.circular(5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
