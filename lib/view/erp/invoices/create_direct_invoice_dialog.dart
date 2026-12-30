import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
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
  final _headCountController = TextEditingController(text: '1');
  final _discountController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  final _paidAmountController = TextEditingController(text: '0');

  String _selectedClientId = 'MANUAL';
  String _animalScope = 'single'; // 'single', 'herd', 'all'
  String _selectedSpecies = 'إبل';
  String _selectedServiceType = 'كشف عيادة بيطرية';
  String _selectedPaymentMethod = 'كاش';
  bool _itemPerHead = true;

  final List<String> _serviceTypes = [
    'كشف عيادة بيطرية',
    'تحاليل وفحوصات مخبرية',
    'عملية جراحية',
    'صرف دوا ومستلزمات صيدلانية',
    'خدمات حقلية وتطعيمات',
  ];

  final List<Map<String, dynamic>> _items = [
    {'name': 'رسوم كشف واستشارة بيطرية', 'qtyPerHead': 1, 'qty': 1, 'unitPrice': 150.0, 'total': 150.0, 'perHead': true},
  ];

  final _itemNameController = TextEditingController();
  final _itemQtyController = TextEditingController(text: '1');
  final _itemPriceController = TextEditingController(text: '100');

  int get _effectiveHeadCount {
    if (_animalScope == 'single') return 1;
    final n = int.tryParse(_headCountController.text.trim()) ?? 1;
    return n < 1 ? 1 : n;
  }

  void _recalculatePerHeadItems() {
    final heads = _effectiveHeadCount;
    for (final item in _items) {
      final isPerHead = item['perHead'] == true;
      final baseQty = (item['qtyPerHead'] as num?)?.toInt() ?? 1;
      final unitPrice = (item['unitPrice'] as num?)?.toDouble() ?? 0.0;
      final effectiveQty = isPerHead ? (baseQty * heads) : baseQty;
      item['qty'] = effectiveQty;
      item['total'] = effectiveQty * unitPrice;
    }
  }

  void _applyClientSelection(String clientId, List<Map<String, dynamic>> clients, VeterinaryProvider provider) {
    setState(() {
      _selectedClientId = clientId;
      if (clientId == 'MANUAL') {
        _clientNameController.clear();
        _phoneController.clear();
        _animalNameController.clear();
        return;
      }
      final matched = clients.where((c) => c['id'] == clientId).toList();
      if (matched.isEmpty) return;
      final client = matched.first;
      _clientNameController.text = client['name']?.toString() ?? '';
      _phoneController.text = client['phone']?.toString() ?? '';
      final animals = (client['animals'] as List?) ?? const [];
      if (_animalScope == 'all') {
        final totalHeads = provider.totalAnimalsCountForClient(client);
        _headCountController.text = (totalHeads > 0 ? totalHeads : 1).toString();
        _animalNameController.text = 'جميع حيوانات العميل';
      } else if (animals.isNotEmpty && animals.first is Map) {
        final firstAnim = animals.first as Map;
        final isHerd = firstAnim['isHerd'] == true || ((firstAnim['headCount'] as num?)?.toInt() ?? 1) > 1;
        _animalScope = isHerd ? 'herd' : 'single';
        final hc = (firstAnim['headCount'] as num?)?.toInt() ?? 1;
        _headCountController.text = hc.toString();
        _animalNameController.text = firstAnim['name']?.toString() ?? '';
        final sp = firstAnim['type']?.toString();
        if (sp != null && provider.speciesList.contains(sp)) {
          _selectedSpecies = sp;
        }
      }
      _recalculatePerHeadItems();
    });
  }

  void _addItem() {
    final name = _itemNameController.text.trim();
    final qtyPerHead = int.tryParse(_itemQtyController.text) ?? 1;
    final price = double.tryParse(_itemPriceController.text) ?? 0.0;
    if (name.isNotEmpty && qtyPerHead > 0 && price >= 0) {
      final effectiveQty = _itemPerHead ? (qtyPerHead * _effectiveHeadCount) : qtyPerHead;
      setState(() {
        _items.add({
          'name': name,
          'qtyPerHead': qtyPerHead,
          'qty': effectiveQty,
          'unitPrice': price,
          'total': effectiveQty * price,
          'perHead': _itemPerHead,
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
  double get _taxable => SafeCast.roundMoney((_subtotal - _discount).clamp(0.0, double.infinity));
  double get _tax => SafeCast.roundMoney(_taxable * 0.15);
  double get _grandTotal => SafeCast.roundMoney(_taxable + _tax);

  void _submitInvoice() {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة صنف واحد على الأقل'), backgroundColor: Colors.red),
      );
      return;
    }

    final paid = double.tryParse(_paidAmountController.text.trim()) ?? 0.0;
    if (paid < 0 || !paid.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال مبلغ مدفوع صحيح (صفر فأكثر)'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_discount < 0 || _discount > _subtotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الخصم يجب أن يكون بين 0 والمجموع الفرعي'), backgroundColor: Colors.red),
      );
      return;
    }
    final accProv = Provider.of<AccountingProvider>(context, listen: false);
    if (accProv.isPeriodClosed(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الفترة المحاسبية الحالية مقفلة — لا يمكن إصدار فاتورة جديدة'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final clientName = _clientNameController.text.trim();
    final headCount = _effectiveHeadCount;
    final baseAnimal = _animalNameController.text.trim();
    final formattedAnimal = VeterinaryProvider.formatAnimalScopeDisplay(
      animalScope: _animalScope,
      headCount: headCount,
      baseName: baseAnimal,
      species: _selectedSpecies,
    );

    final provider = Provider.of<VeterinaryProvider>(context, listen: false);
    final effectivePaid = _selectedPaymentMethod == 'آجل' ? 0.0 : paid;
    final invoiceId = provider.createDirectInvoice(
      clientName: clientName,
      phone: _phoneController.text.trim(),
      animalName: formattedAnimal,
      species: _selectedSpecies,
      serviceType: _selectedServiceType,
      items: _items.map((e) => Map<String, dynamic>.from(e)).toList(),
      discount: _discount,
      notes: _notesController.text.trim(),
      paymentMethod: _selectedPaymentMethod,
      paidAmount: effectivePaid,
      animalScope: _animalScope,
      headCount: headCount,
    );
    if (_selectedPaymentMethod == 'آجل') {
      provider.setInvoiceDeferredPayment(invoiceId, deferred: true);
    }

    accProv.recordInvoiceCreationEntry(
      invoiceId: invoiceId,
      clientName: clientName,
      serviceType: _selectedServiceType,
      netSubtotal: _taxable,
      vatAmount: _tax,
      createdBy: 'موظف الاستقبال',
    );
    final actualPaid = effectivePaid > _grandTotal ? _grandTotal : effectivePaid;
    if (actualPaid > 0 && _selectedPaymentMethod != 'آجل') {
      accProv.recordInvoicePaymentEntry(
        invoiceId: invoiceId,
        clientName: clientName,
        amount: actualPaid,
        paymentMethod: _selectedPaymentMethod,
        createdBy: 'موظف الاستقبال',
      );
      final targetAcc = (_selectedPaymentMethod.contains('بنك') || _selectedPaymentMethod.contains('مدى') || _selectedPaymentMethod.contains('شبكة'))
          ? 'البنك الأهلي السعودي (SNB)'
          : 'خزينة الفرع الرئيسي';
      Provider.of<FinancialProvider>(context, listen: false).addReceiptVoucher(
        account: targetAcc,
        amount: actualPaid,
        party: clientName,
        notes: 'تحصيل عند إصدار الفاتورة $invoiceId',
      );
    }

    if (_selectedServiceType == 'تحاليل وفحوصات مخبرية') {
      try {
        final labProv = Provider.of<LabProvider>(context, listen: false);
        final now = DateTime.now();
        final itemNames = _items
            .map((e) => (e['name'] ?? '').toString().trim())
            .where((n) => n.isNotEmpty)
            .join(' + ');
        final payStatus = actualPaid >= _grandTotal
            ? 'مدفوعة'
            : (actualPaid > 0 ? 'مدفوعة جزئياً' : 'قيد الدفع');
        labProv.addOrder(
          LabSampleOrder(
            id: 'LAB-${now.millisecondsSinceEpoch}',
            barcode: 'SMP-${now.year}-${now.millisecondsSinceEpoch.toString().substring(7)}',
            invoiceId: invoiceId,
            patientName: formattedAnimal,
            speciesOrType: _selectedSpecies,
            doctorName: 'د. الاستقبال',
            testCategory: itemNames.isNotEmpty ? itemNames : 'تحاليل وفحوصات مخبرية',
            deviceName: 'Mindray BC-5000 Vet',
            orderDate: now,
            status: SampleStatus.pendingDevice,
            results: const [],
            testPrice: _taxable,
            patientInfo: VetPatientInfo(
              animalName: formattedAnimal,
              species: _selectedSpecies,
              breed: 'غير محدد',
              age: headCount > 1 ? '$headCount رأس' : 'غير محدد',
              gender: headCount > 1 ? 'مختلط / قطيع' : 'غير محدد',
              weight: '-',
              region: 'حفر الباطن',
              animalScope: _animalScope,
              headCount: headCount,
            ),
          ),
          customerName: clientName,
          customerPhone: _phoneController.text.trim().isNotEmpty
              ? _phoneController.text.trim()
              : 'غير مسجل',
          paymentStatus: payStatus,
          sourceMode: 'فاتورة مباشرة',
        );
      } catch (_) {}
    }

    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم إصدار الفاتورة $invoiceId وترحيل القيد المحاسبي بنجاح'), backgroundColor: Colors.green),
    );
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _phoneController.dispose();
    _animalNameController.dispose();
    _headCountController.dispose();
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
    final vetProv = Provider.of<VeterinaryProvider>(context);
    final speciesList = vetProv.speciesList;
    final clients = vetProv.clientsList;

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
                  Expanded(
                    child: Row(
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
                        const Expanded(
                          child: Text(
                            'إصدار فاتورة تحصيل مباشرة',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
              const Divider(height: 20),

              // Form Scroll Area
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Registered Client Picker + Scope Selector
                      DropdownButtonFormField<String>(
                        initialValue: _selectedClientId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'اختيار عميل مسجل (أو إدخال يدوي)',
                          labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'MANUAL', child: Text('عميل جديد / إدخال يدوي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                          ...clients.map((c) {
                            final totalHeads = vetProv.totalAnimalsCountForClient(c);
                            return DropdownMenuItem(
                              value: c['id'].toString(),
                              child: Text('${c['name']} (${c['phone']}) — $totalHeads رأس', overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          if (val != null) _applyClientSelection(val, clients, vetProv);
                        },
                      ),
                      const SizedBox(height: 12),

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

                      // Animal Scope Tabs: Single vs Herd vs All Client Animals
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('نطاق الفاتورة (حيوان فردي / قطيع / جميع حيوانات العميل):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Colors.brown)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text('حيوان واحد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  selected: _animalScope == 'single',
                                  selectedColor: AppColors.primary,
                                  labelStyle: TextStyle(color: _animalScope == 'single' ? Colors.white : AppColors.textDark),
                                  onSelected: (_) => setState(() {
                                    _animalScope = 'single';
                                    _headCountController.text = '1';
                                    _recalculatePerHeadItems();
                                  }),
                                ),
                                ChoiceChip(
                                  label: const Text('قطيع من عدد حيوانات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  selected: _animalScope == 'herd',
                                  selectedColor: AppColors.primary,
                                  labelStyle: TextStyle(color: _animalScope == 'herd' ? Colors.white : AppColors.textDark),
                                  onSelected: (_) => setState(() {
                                    _animalScope = 'herd';
                                    if ((int.tryParse(_headCountController.text) ?? 1) <= 1) {
                                      _headCountController.text = '10';
                                    }
                                    if (_animalNameController.text.trim().isEmpty) {
                                      _animalNameController.text = 'قطيع $_selectedSpecies';
                                    }
                                    _recalculatePerHeadItems();
                                  }),
                                ),
                                ChoiceChip(
                                  label: const Text('جميع حيوانات العميل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  selected: _animalScope == 'all',
                                  selectedColor: const Color(0xFF0F6224),
                                  labelStyle: TextStyle(color: _animalScope == 'all' ? Colors.white : AppColors.textDark),
                                  onSelected: (_) => setState(() {
                                    _animalScope = 'all';
                                    if (_selectedClientId != 'MANUAL') {
                                      final matched = clients.where((c) => c['id'] == _selectedClientId).toList();
                                      final totalHeads = matched.isNotEmpty ? vetProv.totalAnimalsCountForClient(matched.first) : 1;
                                      _headCountController.text = (totalHeads > 0 ? totalHeads : 1).toString();
                                    } else if ((int.tryParse(_headCountController.text) ?? 1) <= 1) {
                                      _headCountController.text = '5';
                                    }
                                    _animalNameController.text = 'جميع حيوانات العميل';
                                    _recalculatePerHeadItems();
                                  }),
                                ),
                              ],
                            ),
                            if (_animalScope != 'single') ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 150,
                                    child: TextFormField(
                                      controller: _headCountController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'عدد الرؤوس / الحيوانات',
                                        labelStyle: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      ),
                                      onChanged: (_) => setState(() => _recalculatePerHeadItems()),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'سيتم احتساب الكمية والتكلفة والاستهلاك لعدد ($_effectiveHeadCount رأس) تلقائياً للبنود المحددة لكل رأس.',
                                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.brown.shade800),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      LayoutBuilder(builder: (context, rowCons) {
                        final field1 = TextFormField(
                          controller: _animalNameController,
                          decoration: InputDecoration(
                            labelText: _animalScope == 'single' ? 'اسم الحيوان / المريض' : 'وصف القطيع / المجموعة',
                            labelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        );
                        final field2 = DropdownButtonFormField<String>(
                          initialValue: speciesList.contains(_selectedSpecies) ? _selectedSpecies : (speciesList.isNotEmpty ? speciesList.first : null),
                          isExpanded: true,
                          items: speciesList.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSpecies = val);
                          },
                          decoration: const InputDecoration(
                            labelText: 'الفصيلة',
                            labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        );
                        final field3 = DropdownButtonFormField<String>(
                          initialValue: _selectedServiceType,
                          isExpanded: true,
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
                        );
                        if (rowCons.maxWidth < 460) {
                          return Column(
                            children: [
                              field1,
                              const SizedBox(height: 8),
                              Row(children: [
                                Expanded(child: field2),
                                const SizedBox(width: 8),
                                Expanded(child: field3),
                              ]),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: field1),
                            const SizedBox(width: 8),
                            Expanded(child: field2),
                            const SizedBox(width: 8),
                            Expanded(child: field3),
                          ],
                        );
                      }),
                      const SizedBox(height: 16),

                      // Add Items Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('بنود الفاتورة والخدمات:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                          if (_animalScope != 'single')
                            FilterChip(
                              label: Text('لكل رأس (× $_effectiveHeadCount)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              selected: _itemPerHead,
                              onSelected: (v) => setState(() => _itemPerHead = v),
                            ),
                        ],
                      ),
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
                              decoration: InputDecoration(
                                hintText: _animalScope != 'single' && _itemPerHead ? 'للرأس' : 'الكمية',
                                border: const OutlineInputBorder(),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
                            final isPerHead = item['perHead'] == true;
                            final qtyPerHead = (item['qtyPerHead'] as num?)?.toInt() ?? (item['qty'] as num).toInt();
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                border: idx > 0 ? Border(top: BorderSide(color: Colors.grey.shade200)) : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['name'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                        if (_animalScope != 'single')
                                          Text(
                                            isPerHead
                                                ? '$qtyPerHead للرأس × $_effectiveHeadCount رأس (${(item['unitPrice'] as num).toDouble().toStringAsFixed(0)} ر.س/وحدة)'
                                                : 'رسوم موحدة للقطيع بالكامل',
                                            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text('${item['qty']} وحدة', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text('${(item['total'] as num).toDouble().toStringAsFixed(2)} ر.س', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary)),
                                  ),
                                  if (_animalScope != 'single')
                                    IconButton(
                                      tooltip: isPerHead ? 'تحويل لرسوم موحدة' : 'احتساب لكل رأس',
                                      icon: Icon(isPerHead ? Icons.groups_rounded : Icons.looks_one_outlined, size: 18, color: Colors.amber.shade800),
                                      onPressed: () {
                                        setState(() {
                                          item['perHead'] = !isPerHead;
                                          _recalculatePerHeadItems();
                                        });
                                      },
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
                      LayoutBuilder(builder: (context, calcConstraints) {
                        final bool stackCalc = calcConstraints.maxWidth < 460;
                        final leftCol = Column(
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
                              isExpanded: true,
                              items: ['كاش', 'مدى / شبكة', 'تحويل بنكي', 'آجل'].map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis))).toList(),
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
                        );
                        final rightCol = Column(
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
                        );
                        if (stackCalc) {
                          return Column(children: [leftCol, const SizedBox(height: 10), rightCol]);
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: leftCol),
                            const SizedBox(width: 12),
                            Expanded(child: rightCol),
                          ],
                        );
                      }),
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
