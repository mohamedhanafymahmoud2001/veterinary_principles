import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';

class CreateDirectInvoiceDialog extends StatefulWidget {
  const CreateDirectInvoiceDialog({super.key});

  @override
  State<CreateDirectInvoiceDialog> createState() => _CreateDirectInvoiceDialogState();
}

class _CreateDirectInvoiceDialogState extends State<CreateDirectInvoiceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _animalNameController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  final _paidAmountController = TextEditingController(text: '0');

  String _selectedSpecies = 'إبل';
  String _selectedServiceType = 'كشف عيادة بيطرية';
  String _selectedPaymentMethod = 'كاش';

  final List<String> _serviceTypes = [
    'كشف عيادة بيطرية',
    'تحاليل وفحوصات مخبرية',
    'عملية جراحية',
    'صرف دوا ومستلزمات صيدلانية',
    'خدمات حقلية وتطعيمات',
  ];

  final List<Map<String, dynamic>> _items = [
    {'name': 'رسوم كشف واستشارة بيطرية', 'qty': 1, 'unitPrice': 150.0, 'total': 150.0},
  ];

  final _itemNameController = TextEditingController();
  final _itemQtyController = TextEditingController(text: '1');
  final _itemPriceController = TextEditingController(text: '100');

  void _addItem() {
    final name = _itemNameController.text.trim();
    final qty = int.tryParse(_itemQtyController.text) ?? 1;
    final price = double.tryParse(_itemPriceController.text) ?? 0.0;
    if (name.isNotEmpty && qty > 0 && price >= 0) {
      setState(() {
        _items.add({
          'name': name,
          'qty': qty,
          'unitPrice': price,
          'total': qty * price,
        });
        _itemNameController.clear();
        _itemQtyController.text = '1';
        _itemPriceController.text = '100';
      });
    }
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
      });
    }
  }

  double get _subtotal {
    double sum = 0;
    for (var i in _items) {
      sum += (i['total'] as num).toDouble();
    }
    return sum;
  }

  double get _discount => double.tryParse(_discountController.text) ?? 0.0;
  double get _taxable => (_subtotal - _discount).clamp(0.0, double.infinity);
  double get _tax => _taxable * 0.15;
  double get _grandTotal => _taxable + _tax;

  void _submitInvoice() {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة صنف واحد على الأقل'), backgroundColor: Colors.red),
      );
      return;
    }

    final paid = double.tryParse(_paidAmountController.text) ?? 0.0;

    final provider = Provider.of<VeterinaryProvider>(context, listen: false);
    provider.createDirectInvoice(
      clientName: _clientNameController.text.trim(),
      phone: _phoneController.text.trim(),
      animalName: _animalNameController.text.trim().isNotEmpty ? _animalNameController.text.trim() : 'غير محدد',
      species: _selectedSpecies,
      serviceType: _selectedServiceType,
      items: List<Map<String, dynamic>>.from(_items),
      discount: _discount,
      notes: _notesController.text.trim(),
      paymentMethod: _selectedPaymentMethod,
      paidAmount: paid,
    );

    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إصدار فاتورة التحصيل بنجاح'), backgroundColor: Colors.green),
    );
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _phoneController.dispose();
    _animalNameController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    _paidAmountController.dispose();
    _itemNameController.dispose();
    _itemQtyController.dispose();
    _itemPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speciesList = Provider.of<VeterinaryProvider>(context).speciesList;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 650,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add_card_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'إصدار فاتورة تحصيل مباشرة',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Form Scroll Area
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Client & Animal Details Row
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _clientNameController,
                              decoration: const InputDecoration(
                                labelText: 'اسم العميل / المستفيد *',
                                labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'رقم الجوال *',
                                labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _animalNameController,
                              decoration: const InputDecoration(
                                labelText: 'اسم الحيوان / المريض',
                                labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedSpecies,
                              items: speciesList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedSpecies = val);
                              },
                              decoration: const InputDecoration(
                                labelText: 'الفصيلة',
                                labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedServiceType,
                              items: _serviceTypes.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedServiceType = val);
                              },
                              decoration: const InputDecoration(
                                labelText: 'نوع الخدمة',
                                labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Add Items Section
                      const Text('بنود الفاتورة والخدمات:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _itemNameController,
                              decoration: const InputDecoration(
                                hintText: 'اسم الخدمة / العلاج / الفحص',
                                hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _itemQtyController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'الكمية',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _itemPriceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                hintText: 'السعر',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filled(
                            onPressed: _addItem,
                            icon: const Icon(Icons.add, size: 18),
                            style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Items List Container
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: _items.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final item = entry.value;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                border: idx > 0 ? Border(top: BorderSide(color: Colors.grey.shade200)) : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(item['name'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text('${item['qty']} وحدة', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text('${(item['total'] as num).toDouble().toStringAsFixed(2)} ر.س', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                    onPressed: () => _removeItem(idx),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Calculations & Discount Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFormField(
                                  controller: _discountController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(
                                    labelText: 'خصم خاص (ر.س)',
                                    labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedPaymentMethod,
                                  items: ['كاش', 'مدى / شبكة', 'تحويل بنكي', 'آجل'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedPaymentMethod = val);
                                  },
                                  decoration: const InputDecoration(
                                    labelText: 'طريقة الدفع',
                                    labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _paidAmountController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(
                                    labelText: 'المبلغ المدفوع فوراً (ر.س)',
                                    labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Column(
                                    children: [
                                      _buildCalcLine('المجموع الفرعي:', '${_subtotal.toStringAsFixed(2)} ر.س'),
                                      _buildCalcLine('الخصم:', '- ${_discount.toStringAsFixed(2)} ر.س', color: Colors.red),
                                      _buildCalcLine('ضريبة القيمة المضافة 15%:', '${_tax.toStringAsFixed(2)} ر.س'),
                                      const Divider(height: 8),
                                      _buildCalcLine('الإجمالي النهائـي:', '${_grandTotal.toStringAsFixed(2)} ر.س', isBold: true, color: AppColors.primary),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات الفاتورة',
                          labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Actions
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
                      onPressed: _submitInvoice,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('حفظ وإصدار الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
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
    );
  }

  Widget _buildCalcLine(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontFamily: isBold ? 'TajawalM' : 'TajawalR', fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontFamily: isBold ? 'TajawalM' : 'TajawalR', fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        ],
      ),
    );
  }
}
