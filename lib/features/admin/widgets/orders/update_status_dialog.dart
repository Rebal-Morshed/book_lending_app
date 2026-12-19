import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

// Status update result
class StatusUpdateResult {
  final OrderStatus status;
  final String? reason;

  const StatusUpdateResult({
    required this.status,
    this.reason,
  });
}

class UpdateStatusDialog extends StatefulWidget {
  final OrderModel order;

  const UpdateStatusDialog({
    super.key,
    required this.order,
  });

  @override
  State<UpdateStatusDialog> createState() =>
      _UpdateStatusDialogState();
}

class _UpdateStatusDialogState
    extends State<UpdateStatusDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  OrderStatus? _selectedStatus;

  // Translate dialog interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Available adjacent statuses
  List<OrderStatus> get _availableStatuses {
    final previous = widget.order.status.previousStatus;
    final next = widget.order.status.nextStatus;

    return [
      ?previous,
      ?next,
    ];
  }

  // Check if administrator is correcting the status
  bool get _isRollback {
    return _selectedStatus != null &&
        _selectedStatus!.index <
            widget.order.status.index;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  // Confirm order status update
  void _confirmUpdate() {
    if (_selectedStatus == null ||
        !_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      StatusUpdateResult(
        status: _selectedStatus!,

        reason: _isRollback
            ? _reasonController.text.trim()
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AdminSettingsData.instance.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,

      child: AlertDialog(
        backgroundColor: AdminTheme.surface,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        title: Text(
          _t(
            'Update Order Status',
            'تحديث حالة الطلب',
          ),

          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AdminTheme.textPrimary,
          ),
        ),

        content: SizedBox(
          width: 440,

          child: SingleChildScrollView(
            child: Form(
              key: _formKey,

              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    widget.order.orderNumber,

                    textDirection: TextDirection.ltr,

                    style: const TextStyle(
                      color: AdminTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Current order status
                  Text(
                    _t(
                      'Current Status',
                      'الحالة الحالية',
                    ),

                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  StatusBadge.order(
                    widget.order.status,
                  ),

                  const SizedBox(height: 24),

                  // Select new order status
                  Text(
                    _t(
                      'New Status',
                      'الحالة الجديدة',
                    ),

                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<OrderStatus>(
                    initialValue: _selectedStatus,
                    isExpanded: true,

                    decoration: InputDecoration(
                      hintText: _t(
                        'Select new status',
                        'اختر الحالة الجديدة',
                      ),

                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(8),
                      ),
                    ),

                    items: _availableStatuses.map((status) {
                      final isPrevious =
                          status.index <
                              widget.order.status.index;

                      final statusLabel =
                          StatusBadge.orderLabel(status);

                      return DropdownMenuItem<OrderStatus>(
                        value: status,

                        child: Text(
                          isPrevious
                              ? _t(
                                  '$statusLabel (Previous)',
                                  '$statusLabel (الحالة السابقة)',
                                )
                              : _t(
                                  '$statusLabel (Next)',
                                  '$statusLabel (الحالة التالية)',
                                ),

                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),

                    onChanged: (status) {
                      setState(() {
                        _selectedStatus = status;
                      });
                    },

                    validator: (value) {
                      if (value == null) {
                        return _t(
                          'Please select a status',
                          'يرجى اختيار حالة الطلب',
                        );
                      }

                      return null;
                    },
                  ),

                  // Rollback correction information
                  if (_isRollback) ...[
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: AdminTheme.warning
                            .withValues(alpha: 0.12),

                        borderRadius:
                            BorderRadius.circular(8),
                      ),

                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AdminTheme.warning,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              _t(
                                'You are reverting this order '
                                'to a previous status. '
                                'Please provide a reason.',

                                'أنت تعيد الطلب إلى حالة سابقة. '
                                'يرجى توضيح سبب التصحيح.',
                              ),

                              style: const TextStyle(
                                fontSize: 13,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Correction reason
                    TextFormField(
                      controller: _reasonController,
                      maxLines: 3,
                      maxLength: 250,

                      decoration: InputDecoration(
                        labelText: _t(
                          'Correction Reason',
                          'سبب التصحيح',
                        ),

                        hintText: _t(
                          'Explain why the status is being reverted...',
                          'وضح سبب إعادة الطلب إلى الحالة السابقة...',
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(8),
                        ),
                      ),

                      validator: (value) {
                        if (_isRollback &&
                            (value == null ||
                                value.trim().isEmpty)) {
                          return _t(
                            'A correction reason is required',
                            'يجب إدخال سبب التصحيح',
                          );
                        }

                        return null;
                      },
                    ),
                  ],

                  const SizedBox(height: 16),

                  Text(
                    _t(
                      'Confirm the new status before saving.',
                      'تأكد من الحالة الجديدة قبل الحفظ.',
                    ),

                    style: const TextStyle(
                      fontSize: 12,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        actions: [
          // Cancel status update
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },

            child: Text(
              _t('Cancel', 'إلغاء'),
            ),
          ),

          // Save status update
          ElevatedButton(
            onPressed: _selectedStatus == null
                ? null
                : _confirmUpdate,

            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primary,
              foregroundColor: Colors.white,
            ),

            child: Text(
              _t(
                'Confirm Update',
                'تأكيد التحديث',
              ),
            ),
          ),
        ],
      ),
    );
  }
}