import 'package:flutter/material.dart';

import '../../theme/admin_theme.dart';
import '../../models/order_model.dart';
import '../../data/admin_settings_data.dart';

import '../status_badge.dart';

// Payment update result
class PaymentUpdateResult {
  final PaymentStatus status;
  final String? reason;

  const PaymentUpdateResult({
    required this.status,
    this.reason,
  });
}

class UpdatePaymentDialog extends StatefulWidget {
  final OrderModel order;

  const UpdatePaymentDialog({
    super.key,
    required this.order,
  });

  @override
  State<UpdatePaymentDialog> createState() =>
      _UpdatePaymentDialogState();
}

class _UpdatePaymentDialogState
    extends State<UpdatePaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  // Translate dialog interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  // Check whether this is a payment correction
  bool get _isCorrection {
    return widget.order.paymentStatus ==
        PaymentStatus.paid;
  }

  // Determine the new payment status
  PaymentStatus get _newStatus {
    return _isCorrection
        ? PaymentStatus.unpaid
        : PaymentStatus.paid;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  // Confirm payment status update
  void _confirmUpdate() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      PaymentUpdateResult(
        status: _newStatus,
        reason: _isCorrection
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
          _isCorrection
              ? _t(
                  'Correct Payment Status',
                  'تصحيح حالة الدفع',
                )
              : _t(
                  'Confirm Payment',
                  'تأكيد الدفع',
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order reference
                  Text(
                    widget.order.orderNumber,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AdminTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    widget.order.borrowerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AdminTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Total payment amount
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AdminTheme.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AdminTheme.border,
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t(
                            'Order Amount',
                            'قيمة الطلب',
                          ),
                          style: const TextStyle(
                            color: AdminTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          widget.order.totalAmount
                              .toStringAsFixed(2),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AdminTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Payment status transition
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment:
                        WrapCrossAlignment.center,
                    children: [
                      StatusBadge.payment(
                        widget.order.paymentStatus,
                      ),

                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AdminTheme.textSecondary,
                      ),

                      StatusBadge.payment(_newStatus),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Payment correction warning
                  if (_isCorrection) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AdminTheme.warning
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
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
                                'This payment will be marked '
                                'as unpaid. This action corrects '
                                'the payment record and does not '
                                'issue a refund.',

                                'سيتم تغيير حالة الدفع إلى غير مدفوع. '
                                'هذه العملية تصحح سجل الدفع فقط '
                                'ولا تؤدي إلى استرداد الأموال.',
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
                          'Explain the payment correction...',
                          'وضح سبب تصحيح حالة الدفع...',
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(8),
                        ),
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return _t(
                            'A correction reason is required',
                            'يجب إدخال سبب التصحيح',
                          );
                        }

                        return null;
                      },
                    ),
                  ] else
                    Text(
                      _t(
                        'Confirm that the full order amount '
                        'has been received before marking '
                        'this order as paid.',

                        'تأكد من استلام كامل قيمة الطلب '
                        'قبل تغيير حالته إلى مدفوع.',
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),

        actions: [
          // Cancel payment update
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(
              _t('Cancel', 'إلغاء'),
            ),
          ),

          // Confirm payment update
          ElevatedButton(
            onPressed: _confirmUpdate,

            style: ElevatedButton.styleFrom(
              backgroundColor: _isCorrection
                  ? AdminTheme.warning
                  : AdminTheme.primary,
              foregroundColor: _isCorrection
                  ? AdminTheme.textPrimary
                  : Colors.white,
            ),

            child: Text(
              _isCorrection
                  ? _t(
                      'Confirm Correction',
                      'تأكيد التصحيح',
                    )
                  : _t(
                      'Confirm Payment',
                      'تأكيد الدفع',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}