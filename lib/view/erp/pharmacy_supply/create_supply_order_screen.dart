import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class CreateSupplyOrderScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onSubmitted;
  final String department; // 'pharmacy' or 'lab'
  final List<Map<String, dynamic>>? initialItems;

  const CreateSupplyOrderScreen({
    super.key,
    required this.onBack,
    required this.onSubmitted,
    this.department = 'pharmacy',
    this.initialItems,
  });

  @override
  State<CreateSupplyOrderScreen> createState() => _CreateSupplyOrderScreenState();
}

class _CreateSupplyOrderScreenState extends State<CreateSupplyOrderScreen> {
  late final List<Map<String, dynamic>> _items;

  late String _orderId;
  late String _orderDate;

  bool get _isLab => widget.department == 'lab';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _orderId = UniqueIdGenerator.next(_isLab ? 'LAB-SUP' : 'PHM-SUP');
    _orderDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (widget.initialItems != null && widget.initialItems!.isNotEmpty) {
      _items = widget.initialItems!.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      _items = [];
    }
  }

  bool _isLabWarehouseItem(Map<String, dynamic> e, LabProvider labProv) {
    final cat = (e['category'] ?? '').toString();
    if (cat.contains('مخبر') || cat.contains('كواشف')) return true;
    final sku = (e['sku'] ?? '').toString().trim().toUpperCase();
    if (sku.isEmpty) return false;
    return labProv.reagents.any((r) => r.code.toUpperCase() == sku) ||
        labProv.consumables.any((c) => c.code.toUpperCase() == sku);
  }

  bool _matchesWarehouseItem(Map<String, dynamic> a, Map<String, dynamic> b) {
    final bcA = (a['barcode'] ?? '').toString().trim();
    final bcB = (b['barcode'] ?? '').toString().trim();
    if (bcA.isNotEmpty && bcB.isNotEmpty && bcA == bcB) return true;
    final skuA = (a['sku'] ?? '').toString().trim().toUpperCase();
    final skuB = (b['sku'] ?? '').toString().trim().toUpperCase();
    if (skuA.isNotEmpty && skuB.isNotEmpty && skuA == skuB) return true;
    final nameA = (a['name'] ?? '').toString().trim().toLowerCase();
    final nameB = (b['name'] ?? '').toString().trim().toLowerCase();
    return nameA.isNotEmpty && nameB.isNotEmpty && nameA == nameB;
  }

  void _prefillLowStock() {
    final provider = context.read<VeterinaryProvider>();
    final labProv = context.read<LabProvider>();
    final mainItems = provider.mainWarehouseInventoryList;
    final candidates = _isLab
        ? labProv.buildLabSupplyRequestItems()
        : provider.lowStockPharmacyItems;

    int added = 0;
    setState(() {
      for (final c in candidates) {
        final wh = mainItems.firstWhere(
          (m) => _matchesWarehouseItem(m, c),
          orElse: () => {},
        );
        final avail = SafeCast.toInt(wh['mainQty']);
        if (wh.isEmpty || avail <= 0) continue;
        final desired = _isLab
            ? SafeCast.toInt(c['qty'], 1)
            : (avail < 5
                ? avail
                : SafeCast.toInt(c['reorderPoint'], 20).clamp(5, avail));
        final qty = desired.clamp(1, avail);
        final existingIdx = _items.indexWhere((it) => _matchesWarehouseItem(it, wh));
        if (existingIdx != -1) continue;
        _items.add({
          'name': (wh['name'] ?? c['name'] ?? '').toString(),
          'sku': wh['sku'].toString(),
          if ((wh['barcode'] ?? '').toString().trim().isNotEmpty) 'barcode': wh['barcode'].toString().trim(),
          'qty': qty,
          'unit': (c['unit'] ?? wh['unit'] ?? 'وحدة').toString(),
          if (c['usesPerUnit'] != null) 'usesPerUnit': c['usesPerUnit'],
          'batchNo': wh['batchNo']?.toString() ?? c['batchNo']?.toString() ?? '',
          'expiryDate': wh['expiryDate']?.toString() ?? '',
        });
        added++;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(added > 0 ? 'تمت إضافة $added أصناف من النواقص المتاحة بالمخزن الرئيسي' : 'لا توجد نواقص جديدة متاحة بالمخزن الرئيسي حالياً'),
        backgroundColor: added > 0 ? const Color(0xFF0F6224) : AppColors.textGray,
      ),
    );
  }

  void _addItem() {
    final provider = context.read<VeterinaryProvider>();
    final labProv = context.read<LabProvider>();
    final allWarehouse = provider.mainWarehouseInventoryList;
    final scopedWarehouse = _isLab
        ? allWarehouse.where((e) => _isLabWarehouseItem(e, labProv)).toList()
        : allWarehouse.where((e) => !_isLabWarehouseItem(e, labProv)).toList();
    final effectiveSource = scopedWarehouse.isNotEmpty ? scopedWarehouse : allWarehouse;
    final rawWarehouseItems = effectiveSource.where((e) => SafeCast.toInt(e['mainQty']) > 0);
    final warehouseItems = <Map<String, dynamic>>[];
    final seenSkus = <String>{};
    for (final e in rawWarehouseItems) {
      final sku = (e['sku'] ?? '').toString().trim();
      final name = (e['name'] ?? '').toString().trim();
      final key = sku.isNotEmpty ? sku.toLowerCase() : name.toLowerCase();
      if (key.isEmpty || seenSkus.contains(key)) continue;
      seenSkus.add(key);
      warehouseItems.add(e);
    }

    if (warehouseItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isLab
                ? 'لا توجد محاليل أو مستهلكات مخبرية متاحة برصيد موجب في المخزن الرئيسي'
                : 'لا توجد أدوية متاحة برصيد موجب في المخزن الرئيسي — أضف رصيداً للمخزن أولاً',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Map<String, dynamic> selectedItem = warehouseItems.first;
    final initQty = SafeCast.toInt(selectedItem['mainQty'], 1).clamp(1, 10);
    final qtyCtrl = TextEditingController(text: '$initQty');
    final formKey = GlobalKey<FormState>();

    String itemKey(Map<String, dynamic> p) {
      final sku = (p['sku'] ?? '').toString().trim();
      return sku.isNotEmpty ? sku : 'NAME:${(p['name'] ?? '').toString().trim()}';
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [qtyCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => Directionality(
            textDirection: TextDirection.rtl,
            child: Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 440,
                  maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isLab ? 'إضافة مستلزم / كاشف لطلب الإمداد' : 'إضافة دواء لطلب التوريد',
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: itemKey(selectedItem),
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'اسم الصنف / الدواء (من المخزن الرئيسي)',
                            border: OutlineInputBorder(),
                          ),
                          items: warehouseItems.map((p) {
                            return DropdownMenuItem<String>(
                              value: itemKey(p),
                              child: Text(
                                '${p['name']} (متاح: ${p['mainQty']} ${p['unit'] ?? 'عبوة'})',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: (key) {
                            if (key == null) return;
                            final match = warehouseItems.firstWhere(
                              (e) => itemKey(e) == key,
                              orElse: () => {},
                            );
                            if (match.isNotEmpty) {
                              setDlgState(() {
                                selectedItem = match;
                                final maxAvail = SafeCast.toInt(match['mainQty'], 1);
                                final cur = int.tryParse(normalizeAsciiDigits(qtyCtrl.text)) ?? 1;
                                if (cur > maxAvail || cur <= 0) {
                                  qtyCtrl.text = '${maxAvail.clamp(1, 10)}';
                                }
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          decoration: InputDecoration(
                            labelText: 'الكمية المطلوبة (المتاح بالمخزن: ${selectedItem['mainQty']})',
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final qty = int.tryParse(normalizeAsciiDigits(v ?? ''));
                            final maxAvail = SafeCast.toInt(selectedItem['mainQty']);
                            if (qty == null || qty <= 0) return 'أدخل كمية صحيحة أكبر من صفر';
                            if (qty > maxAvail) return 'الكمية المطلوبة تتجاوز المتاح ($maxAvail)';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('إلغاء'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F6224),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                if (!(formKey.currentState?.validate() ?? false)) return;
                                final qty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                                final sku = (selectedItem['sku'] ?? '').toString().trim();
                                final barcode = (selectedItem['barcode'] ?? '').toString().trim();
                                setState(() {
                                  final existingIdx = _items.indexWhere((it) => _matchesWarehouseItem(it, selectedItem));
                                  if (existingIdx != -1) {
                                    final maxAvail = SafeCast.toInt(selectedItem['mainQty']);
                                    final combined = (SafeCast.toInt(_items[existingIdx]['qty']) + qty).clamp(1, maxAvail);
                                    _items[existingIdx]['qty'] = combined;
                                    if (sku.isNotEmpty) _items[existingIdx]['sku'] = sku;
                                    if (barcode.isNotEmpty) _items[existingIdx]['barcode'] = barcode;
                                  } else {
                                    _items.add({
                                      'name': selectedItem['name'].toString(),
                                      'sku': sku,
                                      if (barcode.isNotEmpty) 'barcode': barcode,
                                      'qty': qty,
                                      'unit': selectedItem['unit']?.toString() ?? 'وحدة',
                                      'batchNo': selectedItem['batchNo']?.toString() ?? '',
                                      'expiryDate': selectedItem['expiryDate']?.toString() ?? '',
                                    });
                                  }
                                });
                                Navigator.pop(ctx);
                              },
                              child: const Text('إضافة'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _updateItemQty(int index, int delta) {
    final item = _items[index];
    final current = SafeCast.toInt(item['qty'], 1);
    final mainItem = context.read<VeterinaryProvider>().mainWarehouseInventoryList.firstWhere(
          (e) => _matchesWarehouseItem(e, item),
          orElse: () => {},
        );
    final maxAvail = mainItem.isNotEmpty ? SafeCast.toInt(mainItem['mainQty'], 999999) : 999999;
    final next = current + delta;
    if (next <= 0 || next > maxAvail) return;
    setState(() {
      _items[index]['qty'] = next;
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _submitOrder() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isLab ? 'الرجاء إضافة محلول أو مستهلك مخبري واحد على الأقل' : 'الرجاء إضافة علاج واحد على الأقل',
          ),
        ),
      );
      return;
    }

    final provider = context.read<VeterinaryProvider>();
    provider.addSupplyOrder(
      _orderId,
      _isLab ? 'المختبر البيطري المركزي' : 'صيدلية المبادئ البيطرية',
      ClinicIdentity.mainAddressAr,
      ClinicIdentity.phone,
      List<Map<String, dynamic>>.from(_items),
      department: widget.department,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إرسال طلب إمداد ${_isLab ? 'المختبر' : 'الصيدلية'} للمخزن الرئيسي بنجاح'),
        backgroundColor: const Color(0xFF0F6224),
      ),
    );
    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Bar Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: widget.onBack,
                      ),
                      const SizedBox(width: 8),
                      ErpBreadcrumb(items: [
                        _isLab ? 'المختبر' : 'الصيدلية',
                        _isLab ? 'الكواشف والمستهلكات' : 'مخزون الصيدلية',
                        _isLab ? 'طلب إمداد للمختبر' : 'إنشاء طلب توريد',
                      ]),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      // Print PDF Button
                      ElevatedButton.icon(
                        onPressed: () async {
                          if (_items.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('أضف صنفاً واحداً على الأقل قبل طباعة الطلب')),
                            );
                            return;
                          }
                          try {
                            final path = await LabExportService.exportOfficialDocumentHtml(
                              filePrefix: 'supply_order_$_orderId',
                              docTitle: _isLab ? 'طلب إمداد للمختبر $_orderId' : 'طلب توريد للصيدلية $_orderId',
                              bannerTitle: _isLab
                                  ? 'طلب إمداد كواشف ومستهلكات المختبر - Lab Supply Requisition'
                                  : 'طلب توريد أدوية ومستلزمات الصيدلية - Pharmacy Supply Order',
                              docNumber: _orderId,
                              rightColumnPairs: [
                                MapEntry('الجهة الطالبة', _isLab ? 'المختبر البيطري' : 'الصيدلية البيطرية'),
                                const MapEntry('الجهة الموردة', 'المخزن الرئيسي المركزي'),
                                MapEntry('عدد الأصناف', '${_items.length}'),
                              ],
                              leftColumnPairs: [
                                MapEntry('رقم الطلب', _orderId),
                                MapEntry('تاريخ الطلب', _orderDate),
                                const MapEntry('الحالة', 'طلب إمداد مخزني'),
                              ],
                              sections: [
                                OfficialDocumentSection(
                                  title: 'الأصناف المطلوبة (Requested Items)',
                                  headers: const ['الصنف', 'SKU', 'الكمية', 'الوحدة', 'رقم التشغيلة'],
                                  rows: _items
                                      .map((it) => [
                                            it['name']?.toString() ?? '-',
                                            it['sku']?.toString() ?? '-',
                                            it['qty']?.toString() ?? '0',
                                            it['unit']?.toString() ?? '-',
                                            it['batchNo']?.toString().isNotEmpty == true ? it['batchNo'].toString() : '-',
                                          ])
                                      .toList(),
                                ),
                              ],
                              directorLabel: 'مسؤول المخزن / القسم الطالب',
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('تم تصدير طلب الإمداد الرسمي (PDF/Print): $path'),
                                backgroundColor: const Color(0xFF0F6224),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('تعذر تصدير المستند: $e'), backgroundColor: Colors.red),
                            );
                          }
                        },
                        icon: const Icon(Icons.print_outlined, size: 16),
                        label: const Text('طباعة Pdf', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800020),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      // Send Order Button
                      ElevatedButton.icon(
                        onPressed: _submitOrder,
                        icon: const Icon(Icons.send_outlined, size: 16),
                        label: const Text('إرسال الطلب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F6224),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Document Header info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ID : $_orderId',
                                style: const TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Date : $_orderDate',
                                style: const TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 13,
                                  color: AppColors.textGray,
                                ),
                              ),
                            ],
                          ),

                          // Pharmacy / Lab Branding Header matching Screenshot 2
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: const [
                                  Text(
                                    ClinicIdentity.nameAr,
                                    style: TextStyle(
                                      fontFamily: 'TajawalM',
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    ClinicIdentity.nameEn,
                                    style: TextStyle(
                                      fontFamily: 'TajawalR',
                                      fontSize: 10,
                                      color: AppColors.textGray,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF800020).withValues(alpha: 0.1),
                                ),
                                child: const Icon(Icons.pets, color: Color(0xFF800020), size: 24),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Section Title
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Text(
                            _isLab ? 'مستلزمات وكواشف المختبر:' : 'أدوية ومستلزمات الصيدلية:',
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF800020),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _prefillLowStock,
                                icon: const Icon(Icons.auto_fix_high, size: 16),
                                label: const Text('إدراج النواقص', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF800020),
                                  side: const BorderSide(color: Color(0xFF800020)),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _addItem,
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('إضافة صنف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF800020),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (_items.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFAFA),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 36, color: AppColors.textGray),
                              SizedBox(height: 8),
                              Text(
                                'لا توجد أصناف مضافة في طلب الإمداد بعد — اضغط "إضافة صنف" أو "إدراج النواقص"',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                              ),
                            ],
                          ),
                        )
                      else
                      // Table Matching Screenshot 2
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1),
                            1: FlexColumnWidth(4),
                            2: FlexColumnWidth(3),
                            3: FlexColumnWidth(1.5),
                          },
                          border: TableBorder.symmetric(
                            inside: const BorderSide(color: Color(0xFFF0F0F0), width: 1),
                          ),
                          children: [
                            // Header Row
                            TableRow(
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAFAFA),
                              ),
                              children: const [
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  child: Text('الرقم', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  child: Text('المنتج', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  child: Text('الكمية', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  child: Text('إجراء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                              ],
                            ),

                            // Data Rows
                            ...List.generate(_items.length, (idx) {
                              final item = _items[idx];
                              return TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    child: Text(
                                      '${idx + 1}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                    child: Text(
                                      item['name'] ?? '',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        InkWell(
                                          onTap: () => _updateItemQty(idx, -1),
                                          borderRadius: BorderRadius.circular(14),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.grey.shade400),
                                            ),
                                            child: const Icon(Icons.remove, size: 14, color: AppColors.textDark),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: const Color(0xFF0F6224)),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            '${item['qty']} ${item['unit'] ?? ''}',
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F6224)),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _updateItemQty(idx, 1),
                                          borderRadius: BorderRadius.circular(14),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: const Color(0xFF0F6224)),
                                            ),
                                            child: const Icon(Icons.add, size: 14, color: Color(0xFF0F6224)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: Center(
                                      child: InkWell(
                                        onTap: () => _removeItem(idx),
                                        borderRadius: BorderRadius.circular(20),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.red.shade300),
                                          ),
                                          child: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
