import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/invoice_settlement_service.dart';

class InvoicePaymentDialog extends StatefulWidget {
  final Map<String, dynamic> invoice;

  const InvoicePaymentDialog({super.key, required this.invoice});

  @override
  State<InvoicePaymentDialog> createState() => _InvoicePaymentDialogState();
}

class _InvoicePaymentDialogState extends State<InvoicePaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late double _remainingAmount;
  late TextEditingController _payAmountController;
  late TextEditingController _cashTenderedController;
  late TextEditingController _bankRefController;
  late TextEditingController _notesController;

  String _selectedMethod = 'كاش';
  double _changeToReturn = 0.0;
  DateTime? _deferredDueDate;

  final List<Map<String, dynamic>> _methods = [
    {'name': 'كاش', 'icon': Icons.payments_outlined, 'color': Colors.green},
    {'name': 'مدى / شبكة', 'icon': Icons.credit_card_rounded, 'color': Colors.blue},
    {'name': 'تحويل بنكي', 'icon': Icons.account_balance_outlined, 'color': Colors.purple},
    {'name': 'آجل', 'icon': Icons.assignment_outlined, 'color': Colors.orange},
  ];

  @override
  void initState() {
    super.initState();
    _remainingAmount = (widget.invoice['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    _payAmountController = TextEditingController(text: _remainingAmount.toStringAsFixed(2));
    _cashTenderedController = TextEditingController(text: _remainingAmount.toStringAsFixed(2));
    _bankRefController = TextEditingController();
    _notesController = TextEditingController();
    _calculateCashChange();
  }

  void _calculateCashChange() {
    final payAmount = double.tryParse(_payAmountController.text) ?? 0.0;
    final cashGiven = double.tryParse(_cashTenderedController.text) ?? 0.0;
    setState(() {
      _changeToReturn = (cashGiven - payAmount).clamp(0.0, double.infinity);
    });
  }

  @override
  void dispose() {
    _payAmountController.dispose();
    _cashTenderedController.dispose();
    _bankRefController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitPayment() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_payAmountController.text.trim());
    final bankReference = _bankRefController.text.trim();
    final notes = [
      if (_selectedMethod == 'تحويل بنكي' && bankReference.isNotEmpty)
        'رقم المرجع البنكي: $bankReference',
      if (_notesController.text.trim().isNotEmpty) _notesController.text.trim(),
    ].join(' | ');

    final invoiceId = widget.invoice['id'].toString();
    final veterinary = context.read<VeterinaryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final double paid;
    try {
      paid = InvoiceSettlementService(
        auth: context.read<AuthProvider>(),
        veterinary: veterinary,
        accounting: context.read<AccountingProvider>(),
        financial: context.read<FinancialProvider>(),
        lab: context.read<LabProvider>(),
      ).collect(
        invoiceId: invoiceId,
        amount: amount,
        method: _selectedMethod,
        notes: notes,
        dueDate: _deferredDueDate,
      );
    } on Exception catch (error) {
      final live = veterinary.findInvoiceById(invoiceId);
      setState(() {
        _remainingAmount = (live?['remainingAmount'] as num?)?.toDouble() ?? 0.0;
      });
      messenger.showSnackBar(SnackBar(
        content: Text(error.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red,
      ));
      return;
    }

    Navigator.of(context).pop(true);
    messenger.showSnackBar(SnackBar(
      content: Text(paid == 0
          ? 'تم تأجيل سداد الفاتورة $invoiceId'
          : 'تم ترحيل تحصيل ${paid.toStringAsFixed(2)} ر.س للفاتورة $invoiceId'),
      backgroundColor: paid == 0 ? const Color(0xFF1E3A8A) : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final invoiceId = widget.invoice['id'] ?? '';
    final clientName = widget.invoice['clientName'] ?? '';
    final grandTotal = (widget.invoice['grandTotal'] as num?)?.toDouble() ?? 0.0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dialog Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.point_of_sale_rounded, color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'تحصيل وسداد فاتورة',
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'فاتورة رقم: $invoiceId | العميل: $clientName',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11.5,
                                    color: AppColors.textGray,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Summary Cards (Total vs Remaining)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('إجمالي الفاتورة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          const SizedBox(height: 2),
                          Text(
                            '${grandTotal.toStringAsFixed(2)} ر.س',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 35, color: Colors.grey.shade300),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('المبلغ المتبقي للسداد', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red)),
                            const SizedBox(height: 2),
                            Text(
                              '${_remainingAmount.toStringAsFixed(2)} ر.س',
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment Method Selector
              const Text('اختر طريقة الدفع والتحصيل:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: _methods.map((method) {
                  final isSelected = _selectedMethod == method['name'];
                  final color = method['color'] as Color;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedMethod = method['name'];
                        if (_selectedMethod == 'آجل') {
                          _payAmountController.text = '0.00';
                        }
                      }),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? color : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(method['icon'] as IconData, size: 20, color: isSelected ? color : Colors.grey),
                            const SizedBox(height: 4),
                            Text(
                              method['name'] as String,
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? color : AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Payment Amount Input + Quick Presets
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _payAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      decoration: InputDecoration(
                        labelText: 'المبلغ المراد تحصيله (ر.س)',
                        labelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                        prefixIcon: const Icon(Icons.attach_money_rounded, color: AppColors.primary, size: 18),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onChanged: (_) => _calculateCashChange(),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'يرجى إدخال المبلغ';
                        final parsed = double.tryParse(val.trim());
                        if (parsed == null || parsed < 0 || !parsed.isFinite) {
                          return 'قيمة غير صحيحة';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      _payAmountController.text = _remainingAmount.toStringAsFixed(2);
                      _cashTenderedController.text = _remainingAmount.toStringAsFixed(2);
                      _calculateCashChange();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('كامل المتبقي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Method-specific Inputs (Cash Change / Bank Ref)
              if (_selectedMethod == 'كاش') ...[
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cashTenderedController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        decoration: InputDecoration(
                          labelText: 'المبلغ المستلم من العميل (كاش)',
                          labelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        validator: (value) {
                          final cash = double.tryParse(value?.trim() ?? '');
                          if (cash == null || !cash.isFinite || cash < 0) {
                            return 'أدخل مبلغاً نقدياً صالحاً';
                          }
                          final charge = double.tryParse(_payAmountController.text.trim());
                          if (charge != null && cash < charge) {
                            return 'المبلغ المستلم أقل من المطلوب';
                          }
                          return null;
                        },
                        onChanged: (_) => _calculateCashChange(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('المبلغ المرجع للعميل:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green)),
                          Text(
                            '${_changeToReturn.toStringAsFixed(2)} ر.س',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ] else if (_selectedMethod == 'آجل') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'السداد في أيام أخرى (مناسب للعمليات الممتدة مثل الولادة): يمكنك تسجيل 0 أو دفعة مقدمة الآن واستكمال الباقي لاحقاً على نفس الفاتورة.',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF1E3A8A)),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              _payAmountController.text = '0';
                              _calculateCashChange();
                            },
                            icon: const Icon(Icons.schedule_rounded, size: 15),
                            label: const Text('تأجيل كامل المتبقي ليوم آخر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now().add(const Duration(days: 7)),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2030),
                                builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
                              );
                              if (picked != null) setState(() => _deferredDueDate = picked);
                            },
                            icon: const Icon(Icons.event_available_rounded, size: 15),
                            label: Text(
                              _deferredDueDate != null
                                  ? 'الاستحقاق: ${_deferredDueDate!.year}-${_deferredDueDate!.month.toString().padLeft(2, '0')}-${_deferredDueDate!.day.toString().padLeft(2, '0')}'
                                  : 'تحديد تاريخ الاستحقاق',
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ] else if (_selectedMethod == 'تحويل بنكي') ...[
                TextFormField(
                  controller: _bankRefController,
                  decoration: InputDecoration(
                    labelText: 'رقم المرجع / الحوالة البنكية',
                    labelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Notes Input
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'ملاحظات التحصيل (اختياري)',
                  labelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _submitPayment,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('تأكيد التحصيل والسداد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
