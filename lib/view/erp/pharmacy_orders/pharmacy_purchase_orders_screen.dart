import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class PharmacyPurchaseOrdersScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> order) onSelectOrder;

  const PharmacyPurchaseOrdersScreen({
    super.key,
    required this.onSelectOrder,
  });

  @override
  State<PharmacyPurchaseOrdersScreen> createState() => _PharmacyPurchaseOrdersScreenState();
}

class _PharmacyPurchaseOrdersScreenState extends State<PharmacyPurchaseOrdersScreen> {
  String _searchQuery = '';
  String _filterType = 'فواتير قيد الانتظار';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  static const int _perPage = 15;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showCreateDirectInvoiceModal(BuildContext context) {
    final parentContext = context;
    final vetProv = context.read<VeterinaryProvider>();
    final availableCatalog = <Map<String, dynamic>>[];
    final seenSkus = <String>{};
    for (final item in vetProv.pharmacyInventoryList) {
      final sku = (item['sku'] ?? '').toString().trim();
      final key = sku.isNotEmpty ? sku : 'NAME:${(item['name'] ?? '').toString().trim()}';
      if (key.isEmpty || seenSkus.contains(key)) continue;
      seenSkus.add(key);
      availableCatalog.add({...item, '_dropdownKey': key});
    }
    final clients = vetProv.clientsList;
    final clientNameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final animalNameCtrl = TextEditingController();
    final speciesCtrl = TextEditingController(text: 'إبل');
    final headCountCtrl = TextEditingController(text: '1');

    String selectedClientId = 'MANUAL';
    String animalScope = 'single'; // 'single' | 'herd' | 'all'
    bool multiplyByHeads = true;
    bool dispenseImmediately = false;
    String? modalScanFeedback;
    String? modalValidationError;

    Map<String, dynamic> buildMedRow(Map<String, dynamic> invItem, int heads, bool perHead) {
      final name = (invItem['name'] ?? '').toString();
      final sku = invItem['sku']?.toString();
      final barcode = (invItem['barcode'] ?? '').toString();
      final price = vetProv.getProductSellingPrice(name, barcode: barcode, sku: sku, fallback: 60.0);
      final effectiveQty = perHead ? heads : 1;
      return {
        'name': name,
        if (sku != null && sku.isNotEmpty) 'sku': sku,
        if (barcode.isNotEmpty) 'barcode': barcode,
        '_dropdownKey': invItem['_dropdownKey']?.toString() ?? sku ?? name,
        'perHeadQty': 1,
        'qty': effectiveQty,
        'unitPrice': price,
        'total': price * effectiveQty,
        'availableQty': invItem['availableQty'] ?? 0,
      };
    }

    final List<Map<String, dynamic>> selectedMedicines = availableCatalog.isNotEmpty
        ? [buildMedRow(availableCatalog.first, 1, true)]
        : <Map<String, dynamic>>[];
    String? nextMedKey = availableCatalog.isNotEmpty ? availableCatalog.first['_dropdownKey']?.toString() : null;

    int getHeads() {
      if (animalScope == 'single') return 1;
      final v = int.tryParse(normalizeAsciiDigits(headCountCtrl.text)) ?? 1;
      return v < 1 ? 1 : v;
    }

    void recalcMedicines() {
      final heads = getHeads();
      for (final m in selectedMedicines) {
        final perHeadQty = SafeCast.toInt(m['perHeadQty'], 1);
        final unitPrice = SafeCast.toDouble(m['unitPrice']);
        final qty = multiplyByHeads ? (perHeadQty * heads) : perHeadQty;
        m['qty'] = qty;
        m['total'] = SafeCast.roundMoney(qty * unitPrice);
      }
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => ErpManagedControllers(
        controllers: [clientNameCtrl, phoneCtrl, animalNameCtrl, speciesCtrl, headCountCtrl],
        child: StatefulBuilder(
          builder: (context, setModalState) {
          final int heads = getHeads();
          final double totalSum = selectedMedicines.fold(0.0, (sum, item) => sum + SafeCast.toDouble(item['total']));
          final double vatSum = SafeCast.roundMoney(totalSum * 0.15);
          final double grossTotal = SafeCast.roundMoney(totalSum + vatSum);
          final bool hasOverStock = selectedMedicines.any(
            (m) => SafeCast.toInt(m['qty']) > SafeCast.toInt(m['availableQty']),
          );

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_shopping_cart, color: Color(0xFF2E7D32)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إنشاء فاتورة شراء مباشرة (توجه المريض للصيدلية)',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'صرف أدوية وتطعيمات لفرد أو قطيع أو جميع حيوانات العميل مع حساب الاستهلاك تلقائياً',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 620,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. بيانات العميل ونطاق الحيوان / القطيع',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: selectedClientId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'اختيار عميل مسجل (أو إدخال يدوي)', border: OutlineInputBorder()),
                        items: [
                          const DropdownMenuItem(value: 'MANUAL', child: Text('عميل جديد / إدخال يدوي')),
                          ...clients.map((c) => DropdownMenuItem(
                                value: c['id'].toString(),
                                child: Text('${c['name']} (${c['phone']}) — ${vetProv.totalAnimalsCountForClient(c)} رأس', overflow: TextOverflow.ellipsis),
                              )),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setModalState(() {
                            selectedClientId = v;
                            if (v != 'MANUAL') {
                              final c = clients.cast<Map<String, dynamic>?>().firstWhere(
                                    (e) => e?['id']?.toString() == v,
                                    orElse: () => null,
                                  );
                              if (c != null) {
                                clientNameCtrl.text = c['name']?.toString() ?? '';
                                phoneCtrl.text = c['phone']?.toString() ?? '';
                                final animals = (c['animals'] as List?) ?? const [];
                                if (animals.isNotEmpty && animals.first is Map) {
                                  final first = animals.first as Map;
                                  animalNameCtrl.text = first['name']?.toString() ?? '';
                                  speciesCtrl.text = first['type']?.toString() ?? 'إبل';
                                  final hc = SafeCast.toInt(first['headCount'], 1);
                                  if (first['isHerd'] == true || hc > 1) {
                                    animalScope = 'herd';
                                    headCountCtrl.text = hc.toString();
                                  } else {
                                    animalScope = 'single';
                                    headCountCtrl.text = '1';
                                  }
                                }
                              }
                            }
                            recalcMedicines();
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: clientNameCtrl,
                              decoration: const InputDecoration(labelText: 'اسم العميل *', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              decoration: const InputDecoration(labelText: 'رقم الهاتف *', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text('حيوان واحد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  selected: animalScope == 'single',
                                  selectedColor: AppColors.primary,
                                  labelStyle: TextStyle(color: animalScope == 'single' ? Colors.white : AppColors.textDark),
                                  onSelected: (_) => setModalState(() {
                                    animalScope = 'single';
                                    headCountCtrl.text = '1';
                                    recalcMedicines();
                                  }),
                                ),
                                ChoiceChip(
                                  label: const Text('قطيع من عدد حيوانات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  selected: animalScope == 'herd',
                                  selectedColor: AppColors.primary,
                                  labelStyle: TextStyle(color: animalScope == 'herd' ? Colors.white : AppColors.textDark),
                                  onSelected: (_) => setModalState(() {
                                    animalScope = 'herd';
                                    if ((int.tryParse(headCountCtrl.text) ?? 1) <= 1) headCountCtrl.text = '10';
                                    if (animalNameCtrl.text.trim().isEmpty) animalNameCtrl.text = 'قطيع ${speciesCtrl.text}';
                                    recalcMedicines();
                                  }),
                                ),
                                ChoiceChip(
                                  label: const Text('جميع حيوانات العميل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  selected: animalScope == 'all',
                                  selectedColor: const Color(0xFF2E7D32),
                                  labelStyle: TextStyle(color: animalScope == 'all' ? Colors.white : AppColors.textDark),
                                  onSelected: (_) => setModalState(() {
                                    animalScope = 'all';
                                    if (selectedClientId != 'MANUAL') {
                                      final c = clients.cast<Map<String, dynamic>?>().firstWhere(
                                            (e) => e?['id']?.toString() == selectedClientId,
                                            orElse: () => null,
                                          );
                                      final total = c != null ? vetProv.totalAnimalsCountForClient(c) : 1;
                                      headCountCtrl.text = (total > 0 ? total : 1).toString();
                                    } else if ((int.tryParse(headCountCtrl.text) ?? 1) <= 1) {
                                      headCountCtrl.text = '5';
                                    }
                                    animalNameCtrl.text = 'جميع حيوانات العميل';
                                    recalcMedicines();
                                  }),
                                ),
                              ],
                            ),
                            if (animalScope != 'single') ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 140,
                                    child: TextField(
                                      controller: headCountCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'عدد الرؤوس', filled: true, fillColor: Colors.white, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                                      onChanged: (_) => setModalState(recalcMedicines),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CheckboxListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      title: Text('مضاعفة الكمية لكامل القطيع ($heads رأس)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                      value: multiplyByHeads,
                                      onChanged: (v) => setModalState(() {
                                        multiplyByHeads = v ?? true;
                                        recalcMedicines();
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: animalNameCtrl,
                              decoration: InputDecoration(labelText: animalScope == 'single' ? 'اسم الحيوان' : 'وصف القطيع / المجموعة', border: const OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: speciesCtrl,
                              decoration: const InputDecoration(labelText: 'الفصيلة (إبل / أغنام / خيل / إلخ)', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      BarcodeScanBar(
                        department: 'pharmacy',
                        hintText: 'امسح باركود الدواء بالجهاز المتصل لإضافته للفاتورة...',
                        onScanned: (code) {
                          final found = vetProv.findMedicineByBarcode(code);
                          if (found != null) {
                            setModalState(() {
                              final existingIdx = selectedMedicines.indexWhere((m) =>
                                  (m['barcode'] ?? '').toString() == found['barcode'].toString() ||
                                  (m['sku'] ?? '').toString() == found['sku'].toString() ||
                                  m['name'].toString() == found['name'].toString());
                              if (existingIdx != -1) {
                                selectedMedicines[existingIdx]['perHeadQty'] =
                                    ((selectedMedicines[existingIdx]['perHeadQty'] as num?)?.toInt() ?? 1) + 1;
                                recalcMedicines();
                              } else {
                                selectedMedicines.add({
                                  'name': found['name'],
                                  if ((found['sku'] ?? '').toString().isNotEmpty) 'sku': found['sku'],
                                  if ((found['barcode'] ?? '').toString().isNotEmpty) 'barcode': found['barcode'],
                                  'perHeadQty': 1,
                                  'qty': multiplyByHeads ? heads : 1,
                                  'unitPrice': found['sellingPrice'] ?? 60.0,
                                  'total': (found['sellingPrice'] ?? 60.0) * (multiplyByHeads ? heads : 1),
                                  'availableQty': found['pharmacyQty'] ?? 0,
                                });
                              }
                              modalScanFeedback = 'تمت قراءة باركود ${found['name']} ($code)';
                            });
                          } else {
                            setModalState(() => modalScanFeedback = 'لم يتم العثور على صنف بالباركود ($code)');
                          }
                        },
                      ),
                      if (modalScanFeedback != null) ...[
                        const SizedBox(height: 6),
                        Text(modalScanFeedback!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224))),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '2. الأدوية والمنتجات المطلوبة (من مخزون الصيدلية)',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                          if (availableCatalog.isNotEmpty)
                            SizedBox(
                              width: 240,
                              child: DropdownButtonFormField<String>(
                                value: nextMedKey,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'إضافة دواء',
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                ),
                                items: availableCatalog.map((item) {
                                  final key = item['_dropdownKey'].toString();
                                  final sku = (item['sku'] ?? '').toString();
                                  final price = vetProv.getProductSellingPrice(item['name'].toString(), sku: sku, fallback: 60.0);
                                  return DropdownMenuItem<String>(
                                    value: key,
                                    child: Text(
                                      '${item['name']} (${item['availableQty']} متاح | ${price.toStringAsFixed(0)} ر.س)',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (key) {
                                  if (key == null) return;
                                  final picked = availableCatalog.firstWhere(
                                    (e) => e['_dropdownKey'].toString() == key,
                                    orElse: () => {},
                                  );
                                  if (picked.isEmpty) return;
                                  setModalState(() {
                                    modalValidationError = null;
                                    nextMedKey = key;
                                    final existingIdx = selectedMedicines.indexWhere((m) => m['_dropdownKey'] == key);
                                    if (existingIdx != -1) {
                                      selectedMedicines[existingIdx]['perHeadQty'] =
                                          ((selectedMedicines[existingIdx]['perHeadQty'] as num?)?.toInt() ?? 1) + 1;
                                      recalcMedicines();
                                    } else {
                                      selectedMedicines.add(buildMedRow(picked, heads, multiplyByHeads));
                                    }
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: selectedMedicines.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final med = entry.value;
                            final perHeadQty = (med['perHeadQty'] as num?)?.toInt() ?? 1;
                            final totalQty = (med['qty'] as num).toInt();
                            final availQty = (med['availableQty'] as num?)?.toInt() ?? 0;
                            final overStock = totalQty > availQty;
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: overStock ? Colors.red.shade50 : null,
                                border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: idx == selectedMedicines.length - 1 ? 0 : 1)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: 6,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            Text(med['name'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                                            if ((med['barcode'] ?? '').toString().isNotEmpty)
                                              BarcodeBadgeWidget(barcode: med['barcode'].toString(), compact: true),
                                          ],
                                        ),
                                        Text(
                                          animalScope != 'single' && multiplyByHeads
                                              ? '$perHeadQty للرأس × $heads رأس = $totalQty وحدة (متاح: $availQty)'
                                              : 'الإجمالي: $totalQty وحدة (متاح: $availQty)',
                                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: overStock ? Colors.red.shade700 : AppColors.textGray),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.red),
                                          onPressed: () {
                                            if (perHeadQty > 1) {
                                              setModalState(() {
                                                med['perHeadQty'] = perHeadQty - 1;
                                                recalcMedicines();
                                              });
                                            }
                                          },
                                        ),
                                        Text(animalScope != 'single' && multiplyByHeads ? '$perHeadQty/رأس' : '$totalQty', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold)),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline, size: 18, color: Colors.green),
                                          onPressed: () {
                                            setModalState(() {
                                              med['perHeadQty'] = perHeadQty + 1;
                                              recalcMedicines();
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text('${(med['total'] as num).toDouble().toStringAsFixed(1)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Colors.green, fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                    onPressed: () {
                                      if (selectedMedicines.length > 1) {
                                        setModalState(() => selectedMedicines.removeAt(idx));
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: dispenseImmediately,
                        activeColor: const Color(0xFF2E7D32),
                        onChanged: hasOverStock ? null : (v) => setModalState(() => dispenseImmediately = v ?? false),
                        title: const Text(
                          'صرف الأدوية وخصم المخزون فوراً (التحصيل يتم في الاستقبال)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5),
                        ),
                        subtitle: hasOverStock
                            ? const Text(
                                'لا يمكن الصرف الفوري لوجود صنف يتجاوز الرصيد المتاح بالصيدلية',
                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red),
                              )
                            : const Text(
                                'تُرحّل الفاتورة كـ «جاهزة للتحصيل» في شاشة الاستقبال بدون تحصيل نقدي من الصيدلية',
                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                              ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('الصافي قبل الضريبة:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                                Text('${totalSum.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('ضريبة القيمة المضافة (15%):', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                                Text('${vatSum.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                              ],
                            ),
                            const Divider(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  animalScope == 'single'
                                      ? 'الإجمالي شامل الضريبة:'
                                      : 'إجمالي القطيع ($heads رأس) شامل الضريبة:',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                Text('${grossTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (modalValidationError != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade300),
                          ),
                          child: Text(
                            modalValidationError!,
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red.shade800),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final cname = clientNameCtrl.text.trim();
                    final cphone = phoneCtrl.text.trim();
                    if (cname.isEmpty || cphone.isEmpty) {
                      setModalState(() => modalValidationError = 'يرجى إدخال اسم العميل ورقم الجوال');
                      return;
                    }
                    if (selectedMedicines.isEmpty) {
                      setModalState(() => modalValidationError = 'يرجى إضافة دواء واحد على الأقل');
                      return;
                    }
                    if (dispenseImmediately && hasOverStock) {
                      setModalState(() => modalValidationError = 'الرصيد المتاح لا يكفي للصرف الفوري');
                      return;
                    }
                    final accProv = parentContext.read<AccountingProvider>();
                    if (dispenseImmediately && accProv.isPeriodClosed(DateTime.now())) {
                      setModalState(() => modalValidationError = 'الفترة المحاسبية الحالية مغلقة — لا يمكن الصرف الفوري وترحيل القيد');
                      return;
                    }

                    final h = getHeads();
                    final provider = parentContext.read<VeterinaryProvider>();
                    // التحصيل يتم عبر الاستقبال فقط — الصيدلية تصدر الفاتورة غير مسددة (paidAmount = 0)
                    final orderId = provider.addDirectPharmacyOrder(
                      clientName: cname,
                      phone: cphone,
                      animalName: animalNameCtrl.text.trim().isEmpty ? 'غير محدد' : animalNameCtrl.text.trim(),
                      species: speciesCtrl.text.trim().isEmpty ? 'إبل' : speciesCtrl.text.trim(),
                      medicines: selectedMedicines.map((e) {
                        final copy = Map<String, dynamic>.from(e);
                        copy.remove('_dropdownKey');
                        return copy;
                      }).toList(),
                      animalScope: animalScope,
                      headCount: h,
                      paidAmount: 0.0,
                      paymentMethod: 'آجل',
                    );

                    if (dispenseImmediately) {
                      final dispRes = provider.dispensePharmacyOrder(orderId);
                      if (dispRes['ok'] != true) {
                        // إلغاء الطلب الذي لم يتم صرفه (مثل انتهاء الصلاحية أو إيقاف الصنف) ومنع الإغلاق برسالة نجاح كاذبة
                        provider.cancelPharmacyOrder(orderId);
                        setModalState(() => modalValidationError = dispRes['error']?.toString() ?? 'تعذر الصرف الفوري للطلب');
                        return;
                      }
                      final sales = SafeCast.toDouble(dispRes['totalSales']);
                      final cogs = SafeCast.toDouble(dispRes['totalCogs']);
                      try {
                        accProv.recordPharmacySaleEntry(
                          orderId: orderId,
                          clientName: cname,
                          totalInclusiveOrNet: sales,
                          includesVat: false,
                          cogsAmount: cogs,
                          paymentMethod: 'آجل',
                          isPaid: false,
                          createdBy: 'صيدلي الفرع',
                        );
                      } catch (e) {
                        if (parentContext.mounted) {
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(content: Text('تنبيه محاسبي: ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: Colors.orange),
                          );
                        }
                      }
                    }

                    Navigator.pop(ctx);
                    if (!parentContext.mounted) return;
                    ScaffoldMessenger.of(parentContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          dispenseImmediately
                              ? 'تم إصدار الفاتورة وصرف الأدوية وإحالة مبلغ ${grossTotal.toStringAsFixed(2)} ر.س للاستقبال للتحصيل ($h رأس)'
                              : 'تم حفظ الفاتورة $orderId كطلب معلق ($h رأس) وإحالتها للاستقبال للتحصيل',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: Text(dispenseImmediately ? 'إصدار الفاتورة وصرفها' : 'حفظ كطلب معلق'),
                ),
              ],
            ),
          );
        },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final orders = provider.pharmacyOrdersList;

    final filtered = orders.where((item) {
      final q = _searchQuery.trim().toLowerCase();
      final id = (item['id'] ?? '').toString().toLowerCase();
      final rxBarcode = (item['prescriptionBarcode'] ?? 'rx-$id').toString().toLowerCase();
      final name = (item['clientName'] ?? '').toString().toLowerCase();
      final phone = (item['phone'] ?? '').toString().toLowerCase();
      final booking = (item['bookingNo'] ?? '').toString().toLowerCase();
      final animal = (item['animalName'] ?? '').toString().toLowerCase();
      final medsList = (item['prescribedMedicines'] as List?) ?? const [];
      final medsMatch = medsList.any((m) {
        if (m is! Map) return false;
        return (m['name'] ?? '').toString().toLowerCase().contains(q) ||
            (m['barcode'] ?? '').toString().toLowerCase().contains(q) ||
            (m['sku'] ?? '').toString().toLowerCase().contains(q);
      });
      final matchesSearch = q.isEmpty ||
          id.contains(q) ||
          rxBarcode.contains(q) ||
          name.contains(q) ||
          phone.contains(q) ||
          booking.contains(q) ||
          animal.contains(q) ||
          medsMatch;

      if (_filterType == 'فواتير قيد الانتظار') {
        return matchesSearch && item['status'] == 'قيد الانتظار';
      } else if (_filterType == 'تم الصرف') {
        return matchesSearch && item['status'] == 'تم الصرف';
      }
      return matchesSearch;
    }).toList();

    // Pagination
    final totalPages = (filtered.length / _perPage).ceil().clamp(1, 999);
    if (_currentPage > totalPages) _currentPage = totalPages;
    final startIdx = (_currentPage - 1) * _perPage;
    final endIdx = (startIdx + _perPage).clamp(0, filtered.length);
    final pagedItems = startIdx < filtered.length ? filtered.sublist(startIdx, endIdx) : <Map<String, dynamic>>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Header Bar exactly like screenshot 2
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
                  const ErpBreadcrumb(items: ['الصيدلية', 'طلبات الشراء']),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Search Bar
                      Container(
                        width: 220,
                        height: 36,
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
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'بحث بالعميل أو الجوال أو رقم الطلب...',
                            hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.clear, size: 16, color: AppColors.textGray),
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
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),

                      // Filter Dropdown: فواتير قيد الانتظار / الكل / تم الصرف
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _filterType,
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            items: const [
                              DropdownMenuItem(value: 'فواتير قيد الانتظار', child: Text('فواتير قيد الانتظار')),
                              DropdownMenuItem(value: 'تم الصرف', child: Text('فواتير تم صرفها')),
                              DropdownMenuItem(value: 'الكل', child: Text('جميع الفواتير والطلبات')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _filterType = val;
                                  _currentPage = 1;
                                });
                              }
                            },
                          ),
                        ),
                      ),

                      // Button: إنشاء فاتورة جديدة (توجه مباشر للصيدلية)
                      ElevatedButton.icon(
                        onPressed: () => _showCreateDirectInvoiceModal(context),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('إنشاء فاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Content Grid of Cards with Barcode Order/Drug Quick Scanner
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BarcodeScanBar(
                      department: 'pharmacy',
                      hintText: 'امسح باركود الوصفة (RX-...) لفتح الطلب فوراً أو باركود دواء للتصفية...',
                      onScanned: (code) {
                        final matchedOrder = provider.findPharmacyOrderByBarcodeOrCode(code);
                        if (matchedOrder != null) {
                          widget.onSelectOrder(matchedOrder);
                          return;
                        }
                        setState(() {
                          _searchCtrl.text = code;
                          _searchQuery = code;
                          _filterType = 'الكل';
                          _currentPage = 1;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    if (pagedItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              const Text(
                                'لا توجد طلبات شراء مطابقة حالياً',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: AppColors.textGray),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      const DepartmentPendingAlertsSummary(
                        stageKey: 'pharmacy',
                        stageLabel: 'الصيدلية والمخزون',
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final double availableWidth = constraints.maxWidth;
                          int crossAxisCount = 5;
                          if (availableWidth < 700) {
                            crossAxisCount = 1;
                          } else if (availableWidth < 1000) {
                            crossAxisCount = 2;
                          } else if (availableWidth < 1300) {
                            crossAxisCount = 3;
                          } else if (availableWidth < 1600) {
                            crossAxisCount = 4;
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 196,
                            ),
                            itemCount: pagedItems.length,
                            itemBuilder: (context, idx) {
                              final item = pagedItems[idx];
                              return _buildPatientOrderCard(context, item);
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      // Bottom Pagination Controls
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          TextButton(
                            onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                            child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                          ),
                          ...() {
                            const maxBtns = 5;
                            int startP = (_currentPage - (maxBtns ~/ 2)).clamp(1, (totalPages - maxBtns + 1).clamp(1, totalPages));
                            int endP = (startP + maxBtns - 1).clamp(1, totalPages);
                            return [
                              for (int pageNum = startP; pageNum <= endP; pageNum++)
                                GestureDetector(
                                  onTap: () => setState(() => _currentPage = pageNum),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 2),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: pageNum == _currentPage ? Colors.white : Colors.transparent,
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(color: pageNum == _currentPage ? const Color(0xFF800020) : Colors.grey.shade300),
                                    ),
                                    child: Text(
                                      '$pageNum',
                                      style: TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 12,
                                        color: pageNum == _currentPage ? const Color(0xFF800020) : AppColors.textDark,
                                        fontWeight: pageNum == _currentPage ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                            ];
                          }(),
                          TextButton(
                            onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                            child: const Text('التالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                          ),
                          Text('صفحة $_currentPage من $totalPages', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientOrderCard(BuildContext context, Map<String, dynamic> item) {
    final bool isDirect = item['source'].toString().contains('مباشر');
    final String status = item['status'] ?? 'قيد الانتظار';

    return InkWell(
      onTap: () => widget.onSelectOrder(item),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Header: Avatar & Client Name & Phone
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                  child: const Icon(Icons.person, size: 20, color: Color(0xFF800020)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['clientName'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      Text(
                        item['phone'],
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Reservation ID & Source Tag
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Text('رقم الحجز : ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                      Flexible(
                        child: Text(
                          '${item['bookingNo']}',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  flex: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDirect ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isDirect ? 'توجه مباشر' : 'تحويل عيادة',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 10,
                        color: isDirect ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),

            // Footer: Patient / Herd Name & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        ((item['headCount'] as num?)?.toInt() ?? 1) > 1 ? Icons.groups_rounded : Icons.pets,
                        size: 14,
                        color: AppColors.textGray,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${item['animalName']}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  status,
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 11,
                    color: status == 'تم الصرف'
                        ? const Color(0xFF2E7D32)
                        : status == 'ملغاة'
                            ? Colors.red
                            : const Color(0xFF800020),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if ((item['linkedInvoiceId'] ?? '').toString().isNotEmpty)
              ServicePendingAlertsBanner(
                invoiceId: item['linkedInvoiceId'].toString(),
                compact: true,
                highlightStageKey: 'pharmacy',
              ),
          ],
        ),
      ),
    );
  }
}
