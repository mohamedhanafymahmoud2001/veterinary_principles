import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class MainWarehouseScreen extends StatefulWidget {
  final VoidCallback onNavigateToPurchaseRequisition;
  final VoidCallback onNavigateToSupplyOrders;

  const MainWarehouseScreen({
    super.key,
    required this.onNavigateToPurchaseRequisition,
    required this.onNavigateToSupplyOrders,
  });

  @override
  State<MainWarehouseScreen> createState() => _MainWarehouseScreenState();
}

class _MainWarehouseScreenState extends State<MainWarehouseScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'الكل';
  String _selectedStatusFilter = 'الكل';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  static const int _perPage = 8;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static bool _isExpired(String? rawExpiry) =>
      VeterinaryProvider.isDateExpired(rawExpiry);

  static bool _isExpiringSoon(String? rawExpiry) {
    if (_isExpired(rawExpiry)) return false;
    final parsed = DateTime.tryParse((rawExpiry ?? '').trim());
    if (parsed == null) return false;
    final days = parsed.difference(DateTime.now()).inDays;
    return days >= 0 && days <= 90;
  }

  static String _effectiveStatus(Map<String, dynamic> item) {
    final qty = SafeCast.toInt(item['mainQty']);
    if (qty <= 0) return 'غير متوفر';
    if (_isExpired(item['expiryDate']?.toString())) {
      return 'منتهي الصلاحية';
    }
    if (_isExpiringSoon(item['expiryDate']?.toString())) {
      return 'منتهي الصلاحية قريباً';
    }
    final minLevel = SafeCast.toInt(item['minStockLevel'], 50);
    if (qty <= minLevel) return 'منخفض';
    return 'متوفر';
  }

  void _showItemFormDialog(BuildContext context, {int? editIndex, Map<String, dynamic>? existing}) {
    final isEdit = editIndex != null && existing != null;
    final vetProv = context.read<VeterinaryProvider>();
    final initialSupRaw = existing?['supplier']?.toString().trim() ?? '';
    final supplierNames = vetProv.suppliersList
        .where((s) => s['status'] != 'محظور' || (isEdit && (s['name'] ?? '').trim() == initialSupRaw))
        .map((s) => (s['name'] ?? '').trim())
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList();

    final nameCtrl = TextEditingController(text: existing?['name']?.toString() ?? '');
    final categoryCtrl = TextEditingController(text: existing?['category']?.toString() ?? 'أدوية بيطرية');
    final activeCtrl = TextEditingController(text: existing?['activeIngredients']?.toString() ?? '');
    final skuCtrl = TextEditingController(
      text: existing?['sku']?.toString() ?? UniqueIdGenerator.next('MW'),
    );
    final barcodeCtrl = TextEditingController(
      text: (existing?['barcode'] ?? '').toString().isNotEmpty
          ? existing!['barcode'].toString()
          : VeterinaryProvider.generateEan13Barcode('MW-${DateTime.now().millisecondsSinceEpoch}'),
    );
    final qtyCtrl = TextEditingController(text: isEdit ? '${SafeCast.toInt(existing['mainQty'])}' : '100');
    final minCtrl = TextEditingController(text: existing != null ? '${SafeCast.toInt(existing['minStockLevel'], 50)}' : '50');
    final unitCtrl = TextEditingController(text: existing?['unit']?.toString() ?? 'علبة');
    final costCtrl = TextEditingController(text: existing != null ? '${SafeCast.toDouble(existing['costPrice'])}' : '50.0');
    final priceCtrl = TextEditingController(text: existing != null ? '${SafeCast.toDouble(existing['sellingPrice'])}' : '75.0');
    final batchCtrl = TextEditingController(
      text: existing?['batchNo']?.toString() ?? UniqueIdGenerator.next('BATCH'),
    );
    final expiryCtrl = TextEditingController(
      text: existing?['expiryDate']?.toString() ?? '${DateTime.now().year + 2}-12-31',
    );
    final initialSup = existing?['supplier']?.toString().trim() ?? '';
    String selectedSupplier = supplierNames.contains(initialSup)
        ? initialSup
        : (initialSup.isNotEmpty
            ? initialSup
            : (supplierNames.isNotEmpty ? supplierNames.first : 'مورد عام'));
    if (!supplierNames.contains(selectedSupplier) && selectedSupplier.isNotEmpty) {
      supplierNames.insert(0, selectedSupplier);
    }
    bool postOpeningGl = !isEdit;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => ErpManagedControllers(
        controllers: [
          nameCtrl,
          categoryCtrl,
          activeCtrl,
          skuCtrl,
          barcodeCtrl,
          qtyCtrl,
          minCtrl,
          unitCtrl,
          costCtrl,
          priceCtrl,
          batchCtrl,
          expiryCtrl,
        ],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(isEdit ? Icons.edit_note_outlined : Icons.add_box_outlined, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Text(
                  isEdit ? 'تعديل بيانات الصنف المخزني' : 'إضافة صنف جديد بالمخزن الرئيسي',
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: nameCtrl,
                              decoration: const InputDecoration(labelText: 'اسم الصنف / الدواء *', border: OutlineInputBorder()),
                              validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: categoryCtrl,
                              decoration: const InputDecoration(labelText: 'التصنيف *', border: OutlineInputBorder()),
                              validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: activeCtrl,
                        decoration: const InputDecoration(labelText: 'المادة الفعالة', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: barcodeCtrl,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: 'باركود الدواء (EAN-13) *',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: 'توليد باركود',
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            onPressed: () => setDlgState(() {
                              barcodeCtrl.text = VeterinaryProvider.generateEan13Barcode(
                                '${nameCtrl.text}-${skuCtrl.text}-${DateTime.now().millisecond}',
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: skuCtrl,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'كود الصنف (SKU) *', border: OutlineInputBorder()),
                              validator: (v) {
                                final clean = (v ?? '').trim();
                                if (clean.isEmpty) return 'مطلوب';
                                final dupIdx = vetProv.mainWarehouseInventoryList.indexWhere(
                                  (e) => (e['sku'] ?? '').toString().trim().toLowerCase() == clean.toLowerCase(),
                                );
                                if (dupIdx != -1 && (!isEdit || dupIdx != editIndex)) {
                                  return 'الكود SKU مستخدم لصنف آخر';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: unitCtrl,
                              decoration: const InputDecoration(labelText: 'الوحدة (علبة/زجاجة) *', border: OutlineInputBorder()),
                              validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (!isEdit) ...[
                            Expanded(
                              child: TextFormField(
                                controller: qtyCtrl,
                                keyboardType: TextInputType.number,
                                textDirection: TextDirection.ltr,
                                decoration: const InputDecoration(labelText: 'الكمية بالمخزن الرئيسي *', border: OutlineInputBorder()),
                                validator: (v) {
                                  final val = int.tryParse((v ?? '').trim());
                                  if (val == null || val < 0) return 'أدخل عدداً (>= 0)';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: TextFormField(
                              controller: minCtrl,
                              keyboardType: TextInputType.number,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'حد إعادة الطلب *', border: OutlineInputBorder()),
                              validator: (v) {
                                final val = int.tryParse((v ?? '').trim());
                                if (val == null || val < 0) return 'أدخل عدداً (>= 0)';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: costCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'سعر التكلفة (ر.س) *', border: OutlineInputBorder()),
                              validator: (v) {
                                final val = double.tryParse((v ?? '').trim());
                                if (val == null || val < 0) return 'أدخل سعراً صالحاً';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: priceCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'سعر البيع (ر.س) *', border: OutlineInputBorder()),
                              validator: (v) {
                                final sell = double.tryParse((v ?? '').trim());
                                final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
                                if (sell == null || sell < 0) return 'أدخل سعراً صالحاً';
                                if (sell < cost) return 'سعر البيع أقل من التكلفة';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedSupplier,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'المورد الرئيسي', border: OutlineInputBorder()),
                        items: supplierNames
                            .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDlgState(() => selectedSupplier = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: batchCtrl,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'رقم التشغيلة / الباتش', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: expiryCtrl,
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                labelText: 'تاريخ انتهاء الصلاحية *',
                                hintText: 'YYYY-MM-DD',
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                                  onPressed: () async {
                                    final initDate = DateTime.tryParse(expiryCtrl.text.trim()) ??
                                        DateTime.now().add(const Duration(days: 365));
                                    final picked = await showDatePicker(
                                      context: ctx,
                                      initialDate: initDate,
                                      firstDate: DateTime(2024),
                                      lastDate: DateTime(2036),
                                    );
                                    if (picked != null) {
                                      expiryCtrl.text =
                                          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                    }
                                  },
                                ),
                              ),
                              validator: (v) {
                                if (DateTime.tryParse((v ?? '').trim()) == null) {
                                  return 'تاريخ غير صالح (YYYY-MM-DD)';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      if (!isEdit) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text(
                            'ترحيل تكلفة الرصيد الافتتاحي للأستاذ العام',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5),
                          ),
                          value: postOpeningGl,
                          activeThumbColor: AppColors.primary,
                          onChanged: (v) => setDlgState(() => postOpeningGl = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final minLevel = int.tryParse(normalizeAsciiDigits(minCtrl.text)) ?? 50;
                  final cost = double.tryParse(normalizeAsciiDigits(costCtrl.text)) ?? 0.0;
                  final selling = double.tryParse(normalizeAsciiDigits(priceCtrl.text)) ?? cost;

                  if (isEdit) {
                    vetProv.updateMainWarehouseItemDetails(
                      editIndex,
                      name: nameCtrl.text,
                      category: categoryCtrl.text,
                      activeIngredients: activeCtrl.text,
                      sku: skuCtrl.text,
                      barcode: barcodeCtrl.text,
                      minStockLevel: minLevel,
                      unit: unitCtrl.text,
                      costPrice: cost,
                      sellingPrice: selling,
                      supplier: selectedSupplier,
                      batchNo: batchCtrl.text,
                      expiryDate: expiryCtrl.text,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم تحديث بيانات الصنف بنجاح'), backgroundColor: Color(0xFF0F6224)),
                    );
                    return;
                  }

                  final qty = int.tryParse(normalizeAsciiDigits(qtyCtrl.text)) ?? 0;
                  final openingValue = SafeCast.roundMoney(qty * cost);
                  final accProv = context.read<AccountingProvider>();
                  if (postOpeningGl && openingValue > 0 && accProv.isPeriodClosed(DateTime.now())) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('الفترة المحاسبية مغلقة — تعذر ترحيل قيد الرصيد الافتتاحي'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  try {
                    vetProv.addMainWarehouseItem(
                      name: nameCtrl.text,
                      category: categoryCtrl.text,
                      activeIngredients: activeCtrl.text,
                      sku: skuCtrl.text,
                      barcode: barcodeCtrl.text,
                      mainQty: qty,
                      minStockLevel: minLevel,
                      unit: unitCtrl.text,
                      costPrice: cost,
                      sellingPrice: selling,
                      supplier: selectedSupplier,
                      batchNo: batchCtrl.text,
                      expiryDate: expiryCtrl.text,
                      postOpeningBalance: (value) {
                        if (postOpeningGl && value > 0) {
                          accProv.addInventoryAdjustment(
                            itemName: nameCtrl.text.trim(),
                            amount: value,
                            isShortage: false,
                            reason: 'رصيد افتتاحي مخزني (${skuCtrl.text.trim()})',
                            userId: 'أمين المخزن الرئيسي',
                          );
                        }
                      },
                    );
                  } on Exception catch (error) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(error.toString().replaceFirst('Exception: ', '')),
                      backgroundColor: Colors.red,
                    ));
                    return;
                  }

                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تمت إضافة الصنف بنجاح في المخزن الرئيسي'), backgroundColor: Color(0xFF0F6224)),
                  );
                },
                child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة الصنف'),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  void _confirmDeleteItem(BuildContext context, int actualIdx, Map<String, dynamic> item) {
    final name = (item['name'] ?? '').toString();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: ErpDeleteDialog(
          itemName: name,
          onDelete: () {
            try {
              context.read<VeterinaryProvider>().deleteMainWarehouseItem(actualIdx);
            } on Exception catch (error) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(error.toString().replaceFirst('Exception: ', '')),
                backgroundColor: Colors.red,
              ));
              return;
            }
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تم حذف الصنف "$name" من المخزن الرئيسي')),
            );
          },
        ),
      ),
    );
  }

  void _showTransferStockModal(BuildContext context, int itemIndex, Map<String, dynamic> item) {
    final availableMain = SafeCast.toInt(item['mainQty']);
    if (availableMain <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا تتوفر كمية كافية للتحويل في المخزن الرئيسي'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final qtyCtrl = TextEditingController(text: '${availableMain.clamp(1, 10)}');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => ErpManagedControllers(
        controllers: [qtyCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.swap_horiz, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'تحويل كمية إلى مخزون الصيدلية',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الصنف: ${item['name']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('المتوفر بالمركزي: $availableMain ${item['unit']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'الكمية المراد تحويلها لصيدلية الفرع',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final qty = int.tryParse((v ?? '').trim());
                    if (qty == null || qty <= 0) return 'أدخل كمية صحيحة أكبر من صفر';
                    if (qty > availableMain) return 'الكمية تتجاوز المتوفر ($availableMain)';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final accProv = context.read<AccountingProvider>();
                if (accProv.isPeriodClosed(DateTime.now())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الفترة المحاسبية مغلقة — تعذر تحويل المخزون وترحيل القيد'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                final qty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                try {
                  context.read<VeterinaryProvider>().transferStockToPharmacy(itemIndex, qty, postTransfer: (cost) {
                    accProv.recordWarehouseTransferEntry(
                      referenceId: UniqueIdGenerator.next('MW-TRANSFER'),
                      summary: '${item['name']} ($qty ${item['unit']})',
                      totalCost: cost,
                      createdBy: 'أمين المخزن الرئيسي',
                    );
                  });
                } on Exception catch (error) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(error.toString().replaceFirst('Exception: ', '')),
                    backgroundColor: Colors.red,
                  ));
                  return;
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم تحويل $qty وحدة إلى مخزن الصيدلية وترحيل حركة التكلفة بنجاح'), backgroundColor: const Color(0xFF0F6224)),
                );
              },
              child: const Text('تأكيد التحويل'),
            ),
          ],
          ),
        ),
      ),
    );
  }

  void _showEditQtyModal(BuildContext context, int itemIndex, Map<String, dynamic> item) {
    final currentQty = SafeCast.toInt(item['mainQty']);
    final qtyCtrl = TextEditingController(text: currentQty.toString());
    final reasonCtrl = TextEditingController(text: 'تسوية جرد فعلي بالمخزن الرئيسي');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [qtyCtrl, reasonCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('تحديث الكمية بالمخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('الصنف: ${item['name']}', style: const TextStyle(fontFamily: 'TajawalM')),
                const SizedBox(height: 12),
                TextFormField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الكمية الجديدة بالمخزن الرئيسي', border: OutlineInputBorder()),
                  validator: (v) {
                    final val = int.tryParse((v ?? '').trim());
                    if (val == null || val < 0) return 'أدخل كمية صحيحة (>= 0)';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'سبب التسوية', border: OutlineInputBorder()),
                  validator: (v) => (v ?? '').trim().isEmpty ? 'أدخل السبب' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final newQty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                final accProv = context.read<AccountingProvider>();
                if (accProv.isPeriodClosed(DateTime.now()) && newQty != currentQty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الفترة المحاسبية مغلقة — تعذر تعديل الجرد وترحيل القيد'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                try {
                  context.read<VeterinaryProvider>().updateMainWarehouseQty(itemIndex, newQty, postAdjustment: (adjustment) {
                    final cost = SafeCast.toDouble(adjustment['costAmount']);
                    if (cost > 0) {
                      accProv.addInventoryAdjustment(
                        itemName: adjustment['itemName'] as String,
                        amount: cost,
                        isShortage: adjustment['isShortage'] as bool,
                        reason: '${reasonCtrl.text.trim()} (${adjustment['deltaQty']} وحدة)',
                        userId: 'مسؤول المخزن الرئيسي',
                      );
                    }
                  });
                } on Exception catch (error) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(error.toString().replaceFirst('Exception: ', '')),
                    backgroundColor: Colors.red,
                  ));
                  return;
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تحديث الكمية وترحيل القيد الجردي بنجاح'), backgroundColor: Color(0xFF0F6224)),
                );
              },
              child: const Text('حفظ'),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportInventoryPdf(BuildContext context, List<Map<String, dynamic>> items) async {
    try {
      final nowStr = DateTime.now().toIso8601String().split('T').first;
      final totalVal = items.fold<double>(
        0.0,
        (s, it) => s + SafeCast.toInt(it['mainQty']) * SafeCast.toDouble(it['costPrice']),
      );
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'main_warehouse_stock_$nowStr',
        docTitle: 'تقرير جرد المخزن الرئيسي',
        bannerTitle: 'تقرير جرد وتقييم المخزن الرئيسي المركزي - Main Warehouse Inventory Report',
        docNumber: 'MW-$nowStr',
        rightColumnPairs: [
          MapEntry('عدد الأصناف', '${items.length}'),
          MapEntry('تاريخ الجرد', nowStr),
        ],
        leftColumnPairs: [
          MapEntry('إجمالي قيمة التكلفة', '${totalVal.toStringAsFixed(2)} ر.س'),
          const MapEntry('المستودع', 'المخزن الرئيسي المركزي'),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'قائمة الأصناف والأرصدة',
            headers: const ['SKU', 'الصنف', 'الكمية', 'الوحدة', 'التكلفة', 'الصلاحية', 'الحالة'],
            rows: items
                .map((it) => [
                      (it['sku'] ?? '-').toString(),
                      (it['name'] ?? '-').toString(),
                      '${SafeCast.toInt(it['mainQty'])}',
                      (it['unit'] ?? '-').toString(),
                      '${SafeCast.toDouble(it['costPrice']).toStringAsFixed(2)} ر.س',
                      (it['expiryDate'] ?? '-').toString(),
                      _effectiveStatus(it),
                    ])
                .toList(),
          ),
        ],
        directorLabel: 'أمين المخزن الرئيسي',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير تقرير الجرد بنجاح: $path'), backgroundColor: const Color(0xFF0F6224)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير التقرير: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final inventory = provider.mainWarehouseInventoryList;

    // Categories filter list
    final Set<String> categories = {'الكل', ...inventory.map((e) => e['category'].toString())};

    // Filtered inventory
    final filtered = inventory.where((item) {
      final q = _searchQuery.toLowerCase();
      final nameMatches = q.isEmpty ||
          item['name'].toString().toLowerCase().contains(q) ||
          item['sku'].toString().toLowerCase().contains(q) ||
          (item['barcode'] ?? '').toString().toLowerCase().contains(q) ||
          item['activeIngredients'].toString().toLowerCase().contains(q);
      final catMatches = _selectedCategory == 'الكل' || item['category'] == _selectedCategory;
      final effStatus = _effectiveStatus(item);
      final statusMatches = _selectedStatusFilter == 'الكل' || effStatus == _selectedStatusFilter;

      return nameMatches && catMatches && statusMatches;
    }).toList();

    // Stats calculations
    final lowStockItems = provider.lowStockMainWarehouseItems;
    int totalItems = inventory.length;
    int totalUnits = inventory.fold(0, (sum, item) => sum + SafeCast.toInt(item['mainQty']));
    double totalValuation = inventory.fold(
      0.0,
      (sum, item) => sum + (SafeCast.toInt(item['mainQty']) * SafeCast.toDouble(item['costPrice'])),
    );
    int lowStockCount = lowStockItems.length;
    int expiringCount = inventory.where((i) => _isExpiringSoon(i['expiryDate']?.toString())).length;

    // Pagination
    final totalPages = filtered.isEmpty ? 1 : (filtered.length / _perPage).ceil();
    final safePage = _currentPage.clamp(1, totalPages);
    final startIdx = (safePage - 1) * _perPage;
    final endIdx = (startIdx + _perPage).clamp(0, filtered.length);
    final pagedItems = startIdx < filtered.length ? filtered.sublist(startIdx, endIdx) : <Map<String, dynamic>>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Header Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'إدارة المخزن الرئيسي']),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _exportInventoryPdf(context, filtered),
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18, color: Color(0xFF800020)),
                        label: const Text('تصدير الجرد PDF', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF800020))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF800020)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showItemFormDialog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('إضافة صنف للمخزن', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: widget.onNavigateToPurchaseRequisition,
                        icon: const Icon(Icons.add_shopping_cart, size: 18, color: AppColors.primary),
                        label: const Text('طلب شراء من مورد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // KPI Cards Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isDesktop = constraints.maxWidth > 900;
                        final cardWidth = isDesktop ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'إجمالي الأصناف بالمخزن',
                              value: '$totalItems صنف',
                              icon: Icons.inventory_2_outlined,
                              color: const Color(0xFF1E88E5),
                              subtitle: '$totalUnits وحدة متوفرة إجمالاً',
                            ),
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'قيمة المخزون الإجمالية',
                              value: '${totalValuation.toStringAsFixed(0)} ر.س',
                              icon: Icons.account_balance_wallet_outlined,
                              color: const Color(0xFF43A047),
                              subtitle: 'حسب سعر التكلفة',
                            ),
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'أصناف تحتاج إعادة طلب',
                              value: '$lowStockCount أصناف',
                              icon: Icons.warning_amber_outlined,
                              color: const Color(0xFFFB8C00),
                              subtitle: 'تجاوزت حد المخزون الأدنى',
                            ),
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'قرب انتهاء الصلاحية',
                              value: '$expiringCount أصناف',
                              icon: Icons.event_busy_outlined,
                              color: const Color(0xFFE53935),
                              subtitle: 'خلال الأشهر الثلاثة القادمة',
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    if (lowStockItems.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade300),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) => Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth > 290 ? constraints.maxWidth - 230 : constraints.maxWidth,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.notifications_active_rounded, color: Colors.red.shade700, size: 22),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        'إشعار حد المخزون الأدنى للمخزن الرئيسي: ${lowStockItems.length} أصناف (${lowStockItems.map((e) => e['name']).join('، ')}) وصلت للحد الأدنى — يجب شراؤها من الموردين.',
                                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: Colors.red.shade900),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: widget.onNavigateToPurchaseRequisition,
                                icon: const Icon(Icons.add_shopping_cart, size: 16),
                                label: const Text('إنشاء طلب شراء من الموردين', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF800020),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Controls Header (Search, Filters, Transfer Action)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Search input
                              ConstrainedBox(
                                constraints: const BoxConstraints(minWidth: 220, maxWidth: 440),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F6F8),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFE0E0E0)),
                                  ),
                                  child: TextField(
                                    controller: _searchCtrl,
                                    onChanged: (v) => setState(() {
                                      _searchQuery = v;
                                      _currentPage = 1;
                                    }),
                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: 'بحث باسم الدواء، الكود SKU، أو المادة الفعالة...',
                                      hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                      prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGray),
                                      suffixIcon: _searchQuery.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(Icons.close, size: 16),
                                              onPressed: () {
                                                _searchCtrl.clear();
                                                setState(() {
                                                  _searchQuery = '';
                                                  _currentPage = 1;
                                                });
                                              },
                                            )
                                          : null,
                                      border: InputBorder.none,
                                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                  ),
                                ),
                              ),

                              // Category Filter
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                width: 220,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: categories.contains(_selectedCategory) ? _selectedCategory : 'الكل',
                                    isExpanded: true,
                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                                    items: categories
                                        .map((c) => DropdownMenuItem(value: c, child: Text('التصنيف: $c', maxLines: 1, overflow: TextOverflow.ellipsis)))
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedCategory = val;
                                          _currentPage = 1;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),

                              // Status Filter
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                width: 210,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedStatusFilter,
                                    isExpanded: true,
                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                                    items: const [
                                      DropdownMenuItem(value: 'الكل', child: Text('الحالة: الكل', maxLines: 1, overflow: TextOverflow.ellipsis)),
                                      DropdownMenuItem(value: 'متوفر', child: Text('الحالة: متوفر', maxLines: 1, overflow: TextOverflow.ellipsis)),
                                      DropdownMenuItem(value: 'منخفض', child: Text('الحالة: منخفض', maxLines: 1, overflow: TextOverflow.ellipsis)),
                                      DropdownMenuItem(value: 'غير متوفر', child: Text('الحالة: غير متوفر', maxLines: 1, overflow: TextOverflow.ellipsis)),
                                      DropdownMenuItem(value: 'منتهي الصلاحية قريباً', child: Text('الحالة: موشك على الانتهاء', maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedStatusFilter = val;
                                          _currentPage = 1;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Inventory Data Table
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 1100),
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                                headingRowHeight: 48,
                                dataRowMinHeight: 56,
                                dataRowMaxHeight: 64,
                                columns: const [
                                  DataColumn(label: Text('كود الصنف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('اسم الدواء / المنتج', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('التصنيف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('كمية المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('حد الطلب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('سعر التكلفة / البيع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('المورد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('التشغيلة والانتهاء', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                ],
                                rows: pagedItems.map((item) {
                                  final actualIdx = inventory.indexOf(item);
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEFF6FF),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                item['sku'] ?? '-',
                                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF1D4ED8)),
                                              ),
                                            ),
                                            if ((item['barcode'] ?? '').toString().trim().isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              BarcodeBadgeWidget(barcode: item['barcode'].toString(), compact: true),
                                            ],
                                          ],
                                        ),
                                      ),
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['name'],
                                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              item['activeIngredients'],
                                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                            ),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(item['category'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                      DataCell(
                                        Builder(builder: (_) {
                                          final qty = (item['mainQty'] as num).toInt();
                                          final minLvl = (item['minStockLevel'] as num?)?.toInt() ?? 50;
                                          final ratio = minLvl <= 0 ? 1.0 : (qty / (minLvl * 2)).clamp(0.0, 1.0);
                                          final isLow = qty <= minLvl;
                                          return SizedBox(
                                            width: 125,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      '$qty ',
                                                      style: TextStyle(
                                                        fontFamily: 'TajawalM',
                                                        fontSize: 13.5,
                                                        fontWeight: FontWeight.bold,
                                                        color: isLow ? Colors.red : AppColors.textDark,
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: Text(
                                                        item['unit'],
                                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(3),
                                                  child: LinearProgressIndicator(
                                                    value: ratio,
                                                    minHeight: 4,
                                                    backgroundColor: Colors.grey.shade200,
                                                    color: qty <= 0 ? Colors.red.shade900 : (isLow ? Colors.red : Colors.green),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      ),
                                      DataCell(Text('${item['minStockLevel']} ${item['unit']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('${item['costPrice']} ر.س تكلفة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.blueGrey)),
                                            Text('${item['sellingPrice']} ر.س بيع', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.green)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(item['supplier'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item['batchNo'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.black87)),
                                            Text(item['expiryDate'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.redAccent)),
                                          ],
                                        ),
                                      ),
                                      DataCell(_buildStatusBadge(_effectiveStatus(item))),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Tooltip(
                                              message: 'تحويل إلى مخزون الصيدلية',
                                              child: IconButton(
                                                icon: const Icon(Icons.swap_horiz, color: AppColors.primary, size: 20),
                                                onPressed: () => _showTransferStockModal(context, actualIdx, item),
                                              ),
                                            ),
                                            Tooltip(
                                              message: 'تسوية الكمية بالمخزن',
                                              child: IconButton(
                                                icon: const Icon(Icons.inventory_2_outlined, color: Colors.blue, size: 20),
                                                onPressed: () => _showEditQtyModal(context, actualIdx, item),
                                              ),
                                            ),
                                            Tooltip(
                                              message: 'تعديل بيانات الصنف',
                                              child: IconButton(
                                                icon: const Icon(Icons.edit_outlined, color: Color(0xFF0F6224), size: 20),
                                                onPressed: () => _showItemFormDialog(context, editIndex: actualIdx, existing: item),
                                              ),
                                            ),
                                            Tooltip(
                                              message: 'حذف الصنف',
                                              child: IconButton(
                                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                                onPressed: () => _confirmDeleteItem(context, actualIdx, item),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),

                          // Pagination Footer
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Text(
                                  filtered.isEmpty
                                      ? 'لا توجد أصناف مطابقة للبحث'
                                      : 'عرض ${startIdx + 1} إلى $endIdx من إجمالي ${filtered.length} صنف',
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                ),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(totalPages, (index) {
                                      final pageNum = index + 1;
                                      final isSelected = pageNum == safePage;
                                      return GestureDetector(
                                        onTap: () => setState(() => _currentPage = pageNum),
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 4),
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: isSelected ? AppColors.primary : Colors.transparent,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300),
                                          ),
                                          child: Text(
                                            '$pageNum',
                                            style: TextStyle(
                                              fontFamily: 'TajawalM',
                                              fontSize: 12,
                                              color: isSelected ? Colors.white : AppColors.textDark,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;

    switch (status) {
      case 'متوفر':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        break;
      case 'منخفض':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
        break;
      case 'غير متوفر':
      case 'منتهي الصلاحية':
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        break;
      case 'منتهي الصلاحية قريباً':
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        break;
      default:
        bg = Colors.grey.shade100;
        fg = Colors.grey.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status,
        style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: fg, fontWeight: FontWeight.bold),
      ),
    );
  }
}
