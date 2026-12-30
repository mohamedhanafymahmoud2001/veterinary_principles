import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class ReceivePurchaseShipmentScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ReceivePurchaseShipmentScreen({super.key, required this.onBack});

  @override
  State<ReceivePurchaseShipmentScreen> createState() => _ReceivePurchaseShipmentScreenState();
}

class _ReceivePurchaseShipmentScreenState extends State<ReceivePurchaseShipmentScreen> {
  void _postAccountingForShipment({
    required BuildContext context,
    required Map<String, dynamic> summary,
    required String referenceId,
    double taxRate = 0.15,
  }) {
    final accProv = context.read<AccountingProvider>();
    final finProv = context.read<FinancialProvider>();
    final totalCost = SafeCast.toDouble(summary['totalCost']);
    final supplierSubtotals = (summary['supplierSubtotals'] as Map<String, double>?) ?? {};
    final paymentTerms = (summary['paymentTerms'] ?? 'آجل (ذمم دائنة)').toString();
    final isImmediateCashOrBank = !paymentTerms.contains('آجل');
    final isBankPayment = paymentTerms.contains('بنكي');
    final settleAccount = isBankPayment ? 'بنك الراجحي - الحساب الرئيسي' : 'الخزينة الرئيسية';

    if (totalCost > 0) {
      final errors = <String>[];
      for (final entry in supplierSubtotals.entries) {
        final supName = entry.key;
        final supNet = entry.value;
        final supGross = SafeCast.roundMoney(supNet * (1 + taxRate));
        final billRef = supplierSubtotals.length > 1 ? '$referenceId-$supName' : referenceId;

        finProv.recordSupplierPurchaseBill(
          billId: billRef,
          supplierName: supName,
          company: supName,
          amount: supGross,
        );
        try {
          accProv.recordPurchaseShipmentEntry(
            requisitionId: billRef,
            supplierName: supName,
            subtotalCost: supNet,
            vatRate: taxRate,
            createdBy: 'أمين المخزن الرئيسي',
          );
        } catch (e) {
          errors.add('قيد $supName: ${e.toString().replaceAll("Exception: ", "")}');
        }

        if (isImmediateCashOrBank && supGross > 0) {
          try {
            finProv.recordSupplierPayment(
              supplierName: supName,
              billId: billRef,
              amount: supGross,
              accountUsed: settleAccount,
            );
            final accMatch = accProv.resolveCashOrBankAccount(settleAccount);
            accProv.addVoucher(
              FinancialVoucher(
                id: UniqueIdGenerator.next('VOU'),
                voucherNumber: UniqueIdGenerator.next('PAY'),
                type: VoucherType.payment,
                partyName: supName,
                partyType: 'مورد',
                amount: supGross,
                paymentMethod: isBankPayment ? 'تحويل بنكي' : 'خزينة',
                accountUsed: accMatch.nameAr,
                accountId: accMatch.id,
                date: DateTime.now(),
                statement: 'سداد فوري لاستلام شحنة المشتريات $billRef ($paymentTerms)',
                createdBy: 'أمين المخزن الرئيسي',
              ),
            );
          } catch (e) {
            errors.add('سداد $supName (أُبقيت كذمة دائنة): ${e.toString().replaceAll("Exception: ", "")}');
          }
        }
      }
      if (errors.isNotEmpty) {
        throw Exception(errors.join(' | '));
      }
    }
  }

  void _showDirectSupplierBarcodeIntakeDialog(BuildContext context) {
    final vetProv = context.read<VeterinaryProvider>();
    final rawSupList = vetProv.activeSuppliersList.isNotEmpty ? vetProv.activeSuppliersList : vetProv.suppliersList;
    final suppliers = rawSupList.map((s) => (s['name'] ?? '').toString().trim()).where((s) => s.isNotEmpty).toSet().toList();
    String selectedSupplier = suppliers.isNotEmpty ? suppliers.first : 'مورد عام';
    String paymentTerms = 'آجل (ذمم دائنة)';
    final defaultExp = '${DateTime.now().year + 2}-12-31';

    final nameCtrl = TextEditingController();
    final barcodeCtrl = TextEditingController(text: VeterinaryProvider.generateEan13Barcode('SUP-${DateTime.now().millisecondsSinceEpoch}'));
    final skuCtrl = TextEditingController(text: UniqueIdGenerator.next('SKU'));
    final activeCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'أدوية بيطرية');
    final unitCtrl = TextEditingController(text: 'علبة');
    final dosageCtrl = TextEditingController(text: '500 مللي جرام');
    final qtyCtrl = TextEditingController(text: '50');
    final costCtrl = TextEditingController(text: '60');
    final sellCtrl = TextEditingController(text: '85');
    final batchCtrl = TextEditingController(text: UniqueIdGenerator.next('BATCH'));
    final expCtrl = TextEditingController(text: defaultExp);

    final List<Map<String, dynamic>> stagedItems = [];
    String? feedback;

    showDialog(
      context: context,
      builder: (dlgCtx) => ErpManagedControllers(
        controllers: [
          nameCtrl,
          barcodeCtrl,
          skuCtrl,
          activeCtrl,
          categoryCtrl,
          unitCtrl,
          dosageCtrl,
          qtyCtrl,
          costCtrl,
          sellCtrl,
          batchCtrl,
          expCtrl,
        ],
        child: StatefulBuilder(
          builder: (ctx, setS) {
          void fillFromBarcode(String raw) {
            final clean = vetProv.cleanScannedCode(raw, department: 'warehouse');
            if (clean.isEmpty) return;
            barcodeCtrl.text = clean;
            final found = vetProv.findMedicineByBarcode(clean);
            setS(() {
              if (found != null) {
                nameCtrl.text = found['name'].toString();
                skuCtrl.text = (found['sku'] ?? '').toString();
                activeCtrl.text = (found['activeIngredients'] ?? '').toString();
                categoryCtrl.text = (found['category'] ?? 'أدوية بيطرية').toString();
                unitCtrl.text = (found['unit'] ?? 'علبة').toString();
                dosageCtrl.text = (found['unitDosage'] ?? 'عبوة').toString();
                if (SafeCast.toDouble(found['purchasePrice']) > 0) {
                  costCtrl.text = SafeCast.toDouble(found['purchasePrice']).toStringAsFixed(0);
                }
                if (SafeCast.toDouble(found['sellingPrice']) > 0) {
                  sellCtrl.text = SafeCast.toDouble(found['sellingPrice']).toStringAsFixed(0);
                }
                feedback = 'تم استرجاع بيانات العلاج المسجل مسبقاً للباركود $clean.';
              } else {
                feedback = 'باركود جديد ($clean) — أدخل تفاصيل العلاج لإدراجه في النظام.';
              }
            });
          }

          Map<String, dynamic>? buildRow() {
            final nm = nameCtrl.text.trim();
            final bc = VeterinaryProvider.normalizeBarcode(barcodeCtrl.text);
            if (nm.isEmpty) return null;
            final q = (int.tryParse(qtyCtrl.text.trim()) ?? 0).clamp(0, 1000000);
            if (q <= 0) return null;
            final c = double.tryParse(costCtrl.text.trim()) ?? 0.0;
            final s = double.tryParse(sellCtrl.text.trim()) ?? SafeCast.roundMoney(c * 1.25);
            return {
              'name': nm,
              'barcode': bc.isNotEmpty ? bc : VeterinaryProvider.generateEan13Barcode(nm),
              'sku': skuCtrl.text.trim().isNotEmpty ? skuCtrl.text.trim() : UniqueIdGenerator.next('MW'),
              'activeIngredients': activeCtrl.text.trim().isNotEmpty ? activeCtrl.text.trim() : nm,
              'category': categoryCtrl.text.trim().isNotEmpty ? categoryCtrl.text.trim() : 'أدوية بيطرية',
              'unit': unitCtrl.text.trim().isNotEmpty ? unitCtrl.text.trim() : 'علبة',
              'unitDosage': dosageCtrl.text.trim().isNotEmpty ? dosageCtrl.text.trim() : unitCtrl.text.trim(),
              'supplier': selectedSupplier,
              'receivedQty': q,
              'requestedQty': q,
              'purchaseCost': c,
              'sellingPrice': s,
              'batchNo': batchCtrl.text.trim().isNotEmpty ? batchCtrl.text.trim() : UniqueIdGenerator.next('BATCH'),
              'expiryDate': expCtrl.text.trim().isNotEmpty ? expCtrl.text.trim() : defaultExp,
            };
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 680, maxHeight: MediaQuery.of(ctx).size.height * 0.9),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'استلام وتدريج شحنة مباشرة من المورد بالباركود :',
                                style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: Color(0xFF800020)),
                              ),
                            ),
                            IconButton(onPressed: () => Navigator.pop(dlgCtx), icon: const Icon(Icons.close)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        BarcodeScanBar(
                          department: 'warehouse',
                          hintText: 'امسح باركود عبوة المورد لقراءة الصنف أو تسجيله بالنظام...',
                          onScanned: fillFromBarcode,
                        ),
                        if (feedback != null) ...[
                          const SizedBox(height: 6),
                          Text(feedback!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224))),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedSupplier,
                                isExpanded: true,
                                decoration: const InputDecoration(labelText: 'المورد', border: OutlineInputBorder()),
                                items: (suppliers.isNotEmpty ? suppliers : ['مورد عام'])
                                    .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                                    .toList(),
                                onChanged: (v) => setS(() => selectedSupplier = v ?? selectedSupplier),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: paymentTerms,
                                isExpanded: true,
                                decoration: const InputDecoration(labelText: 'شروط السداد', border: OutlineInputBorder()),
                                items: const [
                                  DropdownMenuItem(value: 'آجل (ذمم دائنة)', child: Text('آجل (ذمم دائنة)')),
                                  DropdownMenuItem(value: 'نقدي (الخزينة)', child: Text('نقدي (الخزينة)')),
                                  DropdownMenuItem(value: 'تحويل بنكي', child: Text('تحويل بنكي')),
                                ],
                                onChanged: (v) => setS(() => paymentTerms = v ?? paymentTerms),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: nameCtrl,
                                decoration: const InputDecoration(labelText: 'اسم العلاج *', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: barcodeCtrl,
                                textDirection: TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText: 'الباركود (EAN-13)',
                                  border: const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                    tooltip: 'توليد باركود تلقائي',
                                    icon: const Icon(Icons.auto_awesome, size: 18),
                                    onPressed: () => setS(() {
                                      barcodeCtrl.text = VeterinaryProvider.generateEan13Barcode(
                                        '${nameCtrl.text}-${DateTime.now().millisecondsSinceEpoch}',
                                      );
                                    }),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: activeCtrl,
                                decoration: const InputDecoration(labelText: 'المادة الفعالة والتركيز', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: categoryCtrl,
                                decoration: const InputDecoration(labelText: 'التصنيف الدوائي', border: OutlineInputBorder()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: skuCtrl,
                                textDirection: TextDirection.ltr,
                                decoration: const InputDecoration(labelText: 'SKU', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: unitCtrl,
                                decoration: const InputDecoration(labelText: 'الوحدة', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: dosageCtrl,
                                decoration: const InputDecoration(labelText: 'التركيز / الجرعة', border: OutlineInputBorder()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: qtyCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'الكمية *', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: costCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'سعر الشراء', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: sellCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'سعر البيع', border: OutlineInputBorder()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: batchCtrl,
                                textDirection: TextDirection.ltr,
                                decoration: const InputDecoration(labelText: 'رقم التشغيلة Batch', border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: expCtrl,
                                textDirection: TextDirection.ltr,
                                decoration: const InputDecoration(labelText: 'الصلاحية YYYY-MM-DD', border: OutlineInputBorder()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              final row = buildRow();
                              if (row == null) {
                                setS(() => feedback = 'يرجى إدخال اسم العلاج والكمية (> 0)');
                                return;
                              }
                              setS(() {
                                stagedItems.add(row);
                                nameCtrl.clear();
                                activeCtrl.clear();
                                barcodeCtrl.text = VeterinaryProvider.generateEan13Barcode('SUP-${DateTime.now().millisecondsSinceEpoch}');
                                skuCtrl.text = UniqueIdGenerator.next('SKU');
                                batchCtrl.text = UniqueIdGenerator.next('BATCH');
                                feedback = 'تمت إضافة "${row['name']}" (${row['barcode']}) للشحنة الواردة.';
                              });
                            },
                            icon: const Icon(Icons.add_circle_outline, size: 17),
                            label: const Text('إضافة الصنف إلى الشحنة (لإدراج عدة أدوية)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                          ),
                        ),
                        if (stagedItems.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ...stagedItems.asMap().entries.map((e) => ListTile(
                                dense: true,
                                tileColor: const Color(0xFFF8FAFC),
                                title: Text('${e.value['name']} — ×${e.value['receivedQty']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                subtitle: Text('باركود: ${e.value['barcode']} | تشغيلة: ${e.value['batchNo']} | بيع: ${e.value['sellingPrice']} ر.س', style: const TextStyle(fontSize: 11)),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                  onPressed: () => setS(() => stagedItems.removeAt(e.key)),
                                ),
                              )),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(onPressed: () => Navigator.pop(dlgCtx), child: const Text('إلغاء')),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: () {
                                final accProv = context.read<AccountingProvider>();
                                if (accProv.isPeriodClosed(DateTime.now())) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(content: Text('الفترة المحاسبية الحالية مغلقة'), backgroundColor: Colors.red),
                                  );
                                  return;
                                }
                                final finalList = stagedItems.map((e) => Map<String, dynamic>.from(e)).toList();
                                final pending = buildRow();
                                if (pending != null) finalList.add(pending);
                                if (finalList.isEmpty) {
                                  setS(() => feedback = 'يرجى إدخال صنف دوائي واحد على الأقل');
                                  return;
                                }
                                final summary = vetProv.receiveDirectSupplierShipmentWithBarcodes(
                                  supplierName: selectedSupplier,
                                  items: finalList,
                                  paymentTerms: paymentTerms,
                                );
                                if (summary['ok'] != true) {
                                  setS(() => feedback = summary['error']?.toString() ?? 'تعذر استلام الشحنة');
                                  return;
                                }
                                String? accWarning;
                                try {
                                  _postAccountingForShipment(
                                    context: context,
                                    summary: summary,
                                    referenceId: summary['requisitionId'].toString(),
                                  );
                                } catch (e) {
                                  accWarning = e.toString().replaceAll('Exception: ', '');
                                }
                                Navigator.pop(dlgCtx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      accWarning == null
                                          ? 'تم إدراج ${finalList.length} أصناف بالباركود وتفاصيل العلاج بالمخزن الرئيسي والدليل'
                                          : 'تم إدراج ${finalList.length} أصناف مع تنبيه محاسبي: $accWarning',
                                    ),
                                    backgroundColor: accWarning == null ? const Color(0xFF0F6224) : Colors.orange.shade800,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                              label: const Text('اعتماد الاستلام والإدراج بالباركود', style: TextStyle(fontFamily: 'TajawalB')),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        ),
      ),
    );
  }

  void _showShipmentDetailsDialog(BuildContext context, Map<String, dynamic> reqData) {
    final items = (reqData['items'] as List?) ?? [];
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('تفاصيل الشحنة - ${reqData['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold)),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الحالة: ${reqData['status'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
                  Text('شروط السداد: ${reqData['paymentTerms'] ?? 'آجل'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                  const Divider(height: 18),
                  ...items.map((it) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('• ${it['name']} — مستلم: ${it['receivedQty'] ?? it['requestedQty']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                if ((it['barcode'] ?? '').toString().isNotEmpty)
                                  BarcodeBadgeWidget(barcode: it['barcode'].toString(), compact: true),
                              ],
                            ),
                            Text(
                              'التشغيلة: ${it['batchNo'] ?? '-'} | الصلاحية: ${it['expiryDate'] ?? '-'} | المادة الفعالة: ${it['activeIngredients'] ?? '-'}',
                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
          ],
        ),
      ),
    );
  }

  void _showReceiveDialog(BuildContext context, Map<String, dynamic> reqData, {required bool isDesktop, required bool isTablet}) {
    final provider = context.read<VeterinaryProvider>();
    final items = (reqData['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final defaultExp = '${DateTime.now().year + 2}-01-01';
    for (int i = 0; i < items.length; i++) {
      items[i]['receivedQty'] ??= SafeCast.toInt(items[i]['requestedQty']);
      final curBatch = (items[i]['batchNo'] ?? '').toString().trim();
      if (curBatch.isEmpty) {
        items[i]['batchNo'] = 'B-${DateTime.now().year}-${(i + 1).toString().padLeft(2, '0')}';
      }
      final curExp = (items[i]['expiryDate'] ?? '').toString().trim();
      if (curExp.isEmpty || DateTime.tryParse(curExp) == null) {
        items[i]['expiryDate'] = defaultExp;
      }
      final curBarcode = (items[i]['barcode'] ?? '').toString().trim();
      if (curBarcode.isEmpty) {
        items[i]['barcode'] = VeterinaryProvider.generateEan13Barcode('${items[i]['name']}-${items[i]['sku']}-$i');
      }
      items[i]['activeIngredients'] ??= items[i]['name'];
      items[i]['category'] ??= 'أدوية بيطرية';
      items[i]['unit'] ??= 'علبة';
      items[i]['unitDosage'] ??= items[i]['unit'];
    }
    final batchCtrls = items.map((it) => TextEditingController(text: (it['batchNo'] ?? '').toString())).toList();
    final expCtrls = items.map((it) => TextEditingController(text: (it['expiryDate'] ?? '').toString())).toList();
    final qtyCtrls = items.map((it) => TextEditingController(text: '${it['receivedQty'] ?? 0}')).toList();
    final barcodeCtrls = items.map((it) => TextEditingController(text: (it['barcode'] ?? '').toString())).toList();
    final activeCtrls = items.map((it) => TextEditingController(text: (it['activeIngredients'] ?? '').toString())).toList();
    final catCtrls = items.map((it) => TextEditingController(text: (it['category'] ?? 'أدوية بيطرية').toString())).toList();
    final sellCtrls = items.map((it) => TextEditingController(text: '${it['sellingPrice'] ?? SafeCast.roundMoney(SafeCast.toDouble(it['purchaseCost']) * 1.25)}')).toList();
    final formKey = GlobalKey<FormState>();
    String? scanFeedback;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [
          ...batchCtrls,
          ...expCtrls,
          ...qtyCtrls,
          ...barcodeCtrls,
          ...activeCtrls,
          ...catCtrls,
          ...sellCtrls,
        ],
        child: StatefulBuilder(
          builder: (ctx, setModalState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(maxWidth: isDesktop ? 760 : (isTablet ? 640 : 480)),
              width: MediaQuery.of(context).size.width * 0.95,
              padding: EdgeInsets.all(isDesktop ? 24 : (isTablet ? 20 : 16)),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'استلام الشحنة بالباركود وتدريج الصلاحيات - ${reqData['id']}',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 17 : 15, fontWeight: FontWeight.bold, color: const Color(0xFF800020)),
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      BarcodeScanBar(
                        department: 'warehouse',
                        hintText: 'امسح باركود العلاج القادم من المورد لربطه بصنف الشحنة...',
                        onScanned: (code) {
                          int matchIdx = barcodeCtrls.indexWhere((c) => c.text.trim().toLowerCase() == code.toLowerCase());
                          if (matchIdx == -1) {
                            final found = provider.findMedicineByBarcode(code);
                            if (found != null) {
                              matchIdx = items.indexWhere((it) => (it['name'] ?? '').toString() == found['name'].toString());
                            }
                          }
                          setModalState(() {
                            if (matchIdx != -1) {
                              barcodeCtrls[matchIdx].text = code;
                              final cur = int.tryParse(qtyCtrls[matchIdx].text.trim()) ?? 0;
                              qtyCtrls[matchIdx].text = '${cur + 1}';
                              scanFeedback = 'تم التحقق بالباركود $code للصنف "${items[matchIdx]['name']}" (+1)';
                            } else {
                              scanFeedback = 'تمت قراءة الباركود $code — يمكنك ربطه بأي صنف بالأسفل أو استخدام الإدراج المباشر.';
                            }
                          });
                        },
                      ),
                      if (scanFeedback != null) ...[
                        const SizedBox(height: 6),
                        Text(scanFeedback!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224))),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        'شروط الدفع: ${reqData['paymentTerms'] ?? 'آجل (ذمم دائنة)'} — تأكد من الباركود وتفاصيل العلاج والكميات وأرقام التشغيلات وتواريخ الصلاحية:',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 12.5 : 11.5, color: AppColors.textGray),
                      ),
                      const SizedBox(height: 14),

                      ...List.generate(items.length, (idx) {
                        final item = items[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: EdgeInsets.all(isDesktop ? 16 : 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الدواء: ${item['name']} (المطلوب: ${item['requestedQty']} عبوة) - المورد: ${item['supplier'] ?? 'غير محدد'}',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 13, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      controller: barcodeCtrls[idx],
                                      textDirection: TextDirection.ltr,
                                      decoration: InputDecoration(
                                        labelText: 'باركود العلاج (EAN-13) *',
                                        border: const OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          tooltip: 'توليد باركود تلقائي',
                                          icon: const Icon(Icons.auto_awesome, size: 16),
                                          onPressed: () => setModalState(() {
                                            barcodeCtrls[idx].text = VeterinaryProvider.generateEan13Barcode('${item['name']}-${item['sku']}-$idx-${DateTime.now().millisecond}');
                                          }),
                                        ),
                                      ),
                                      validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: sellCtrls[idx],
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      decoration: const InputDecoration(labelText: 'سعر البيع', border: OutlineInputBorder()),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: activeCtrls[idx],
                                      decoration: const InputDecoration(labelText: 'المادة الفعالة والتركيز', border: OutlineInputBorder()),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: catCtrls[idx],
                                      decoration: const InputDecoration(labelText: 'التصنيف', border: OutlineInputBorder()),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 100,
                                    child: TextFormField(
                                      controller: qtyCtrls[idx],
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'المستلم', border: OutlineInputBorder()),
                                      validator: (v) {
                                        final q = int.tryParse(v?.trim() ?? '');
                                        return (q == null || q <= 0) ? 'غير صالح' : null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: batchCtrls[idx],
                                      decoration: const InputDecoration(labelText: 'رقم التشغيلة (Batch)', border: OutlineInputBorder()),
                                      validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: expCtrls[idx],
                                      decoration: InputDecoration(
                                        labelText: 'الصلاحية (YYYY-MM-DD)',
                                        border: const OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.calendar_today, size: 16),
                                          onPressed: () async {
                                            final picked = await showDatePicker(
                                              context: ctx,
                                              initialDate: DateTime.tryParse(expCtrls[idx].text.trim()) ??
                                                  DateTime.now().add(const Duration(days: 365)),
                                              firstDate: DateTime.now(),
                                              lastDate: DateTime(2040),
                                            );
                                            if (picked != null) {
                                              setModalState(() {
                                                expCtrls[idx].text = SafeCast.formatDate(picked);
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                      validator: (v) {
                                        final parsed = DateTime.tryParse(v?.trim() ?? '');
                                        if (parsed == null) return 'صيغة YYYY-MM-DD';
                                        final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                                        if (!parsed.isAfter(today)) return 'منتهي الصلاحية!';
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (!formKey.currentState!.validate()) return;
                              final accProv = context.read<AccountingProvider>();
                              if (accProv.isPeriodClosed(DateTime.now())) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(content: Text('الفترة المحاسبية الحالية مغلقة، لا يمكن ترحيل فاتورة الاستلام'), backgroundColor: Colors.red),
                                );
                                return;
                              }

                              for (int i = 0; i < items.length; i++) {
                                items[i]['barcode'] = VeterinaryProvider.normalizeBarcode(barcodeCtrls[i].text);
                                items[i]['activeIngredients'] = activeCtrls[i].text.trim();
                                items[i]['category'] = catCtrls[i].text.trim();
                                items[i]['sellingPrice'] = double.tryParse(sellCtrls[i].text.trim()) ?? items[i]['sellingPrice'];
                                items[i]['batchNo'] = batchCtrls[i].text.trim();
                                items[i]['expiryDate'] = expCtrls[i].text.trim();
                                items[i]['receivedQty'] = SafeCast.toInt(qtyCtrls[i].text.trim());
                              }

                              final summary = provider.receiveAndStockPurchaseShipment(reqData['id'], items);
                              if (summary['ok'] != true) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text(summary['error']?.toString() ?? 'تعذر استلام الشحنة'), backgroundColor: Colors.red),
                                );
                                return;
                              }

                              final taxRate = reqData['taxRate'] != null ? SafeCast.toDouble(reqData['taxRate']) : 0.15;
                              try {
                                _postAccountingForShipment(
                                  context: context,
                                  summary: summary,
                                  referenceId: reqData['id'].toString(),
                                  taxRate: taxRate,
                                );

                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم استلام الشحنة بالباركود وتدريج التشغيلات بالمخزن الرئيسي وترحيل القيود للموردين بنجاح'),
                                    backgroundColor: Color(0xFF0F6224),
                                  ),
                                );
                              } catch (e) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم إدراج المخزون مع تنبيه مالي: ${e.toString().replaceAll("Exception: ", "")}'),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.inventory_2_outlined, size: 16),
                            label: const Text('تأكيد الاستلام وتدريج المخزن بالباركود', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F6224),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 20 : 16, vertical: isDesktop ? 12 : 10),
                            ),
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

  Widget _buildShipmentCard(Map<String, dynamic> req, {required bool isDesktop, required bool isTablet}) {
    final status = req['status'] ?? '';
    final isStocked = status == 'تم استلام الشحنة وتدريجها';
    final isPOCreated = status == 'تم إصدار أمر الشراء (PO)';
    final items = (req['items'] as List?) ?? [];

    return Container(
      margin: EdgeInsets.only(bottom: isDesktop ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      padding: EdgeInsets.all(isDesktop ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('شحنة طلب رقم: ${req['id']} | التاريخ: ${req['date']}', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 13, fontWeight: FontWeight.bold)),
              ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 10, vertical: isDesktop ? 4 : 3),
                    decoration: BoxDecoration(
                      color: isStocked ? const Color(0xFF0F6224).withValues(alpha: 0.1) : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isStocked ? const Color(0xFF0F6224) : Colors.orange),
                    ),
                    child: Text(
                      isStocked ? 'تم إدراج الشحنة بالصلاحيات بالمخزن الرئيسي' : status,
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 12 : 11, color: isStocked ? const Color(0xFF0F6224) : Colors.orange.shade800, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: items.map((it) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 10, vertical: isDesktop ? 6 : 5),
                decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(6)),
                child: Text('${it['name']} (الكمية: ${it['requestedQty']}) - Batch: ${it['batchNo'] ?? 'غير محدد'} - Expiry: ${it['expiryDate'] ?? 'غير محدد'}', style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 12 : 11)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          if (isPOCreated)
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: () => _showReceiveDialog(context, req, isDesktop: isDesktop, isTablet: isTablet),
                icon: const Icon(Icons.add_task, size: 16),
                label: const Text('إدخال تواريخ الصلاحية واستلام بالمخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F6224),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: isDesktop ? 10 : 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildShipmentTableRow(Map<String, dynamic> req, {required bool isHeader, required bool isDesktop}) {
    final status = req['status'] ?? '';
    final isStocked = status == 'تم استلام الشحنة وتدريجها';
    final isPOCreated = status == 'تم إصدار أمر الشراء (PO)';
    final items = (req['items'] as List?) ?? [];

    final textStyle = isHeader
        ? TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 12 : 11, fontWeight: FontWeight.bold)
        : TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 11.5 : 11);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: isDesktop ? 12 : 10),
      decoration: BoxDecoration(
        color: isHeader ? Colors.grey.shade100 : Colors.transparent,
        border: Border(top: BorderSide(color: isHeader ? Colors.transparent : Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(isHeader ? 'رقم الطلب / التاريخ' : '${req['id']} | ${req['date']}', style: textStyle.copyWith(fontWeight: isHeader ? FontWeight.bold : FontWeight.normal, fontFamily: isHeader ? 'TajawalM' : 'TajawalM'))),
          Expanded(flex: 2, child: Text(isHeader ? 'الأصناف' : '${items.length} صنف', textAlign: TextAlign.center, style: textStyle)),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.center,
              child: isHeader
                  ? Text('الحالة', textAlign: TextAlign.center, style: textStyle)
                  : Container(
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 10 : 8, vertical: isDesktop ? 4 : 3),
                      decoration: BoxDecoration(
                        color: isStocked ? const Color(0xFF0F6224).withValues(alpha: 0.1) : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isStocked ? const Color(0xFF0F6224) : Colors.orange),
                      ),
                      child: Text(
                        isStocked ? 'مدرج بالمخزن' : status,
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 11 : 10, fontWeight: FontWeight.bold, color: isStocked ? const Color(0xFF0F6224) : Colors.orange.shade800),
                      ),
                    ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.center,
              child: isHeader
                  ? Text('إجراء', textAlign: TextAlign.center, style: textStyle)
                  : (isPOCreated
                      ? IconButton(
                          icon: const Icon(Icons.add_task, size: 18, color: Color(0xFF0F6224)),
                          onPressed: () => _showReceiveDialog(context, req, isDesktop: isDesktop, isTablet: false),
                          tooltip: 'استلام وتدريج',
                        )
                      : IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                          onPressed: () => _showShipmentDetailsDialog(context, req),
                          tooltip: 'عرض التفاصيل',
                        )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String label, String value, IconData icon, Color color, {required bool isDesktop}) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 16 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 11.5 : 11, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 16 : 15, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final list = provider.purchaseRequisitionsList;

    final pendingShipments = list.where((req) => req['status'] == 'تم إصدار أمر الشراء (PO)').length;
    final stockedShipments = list.where((req) => req['status'] == 'تم استلام الشحنة وتدريجها').length;
    final totalItems = list.fold<int>(0, (sum, req) => sum + ((req['items'] as List?)?.length ?? 0));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 900;
            final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
            final headerFontSize = isDesktop ? 20.0 : (isTablet ? 18.0 : 16.0);

            return Column(
              children: [
                // Top Bar Header
                Container(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 14),
                  color: Colors.white,
                  child: Row(
                    children: [
                      IconButton(icon: const Icon(Icons.arrow_forward), onPressed: widget.onBack),
                      const SizedBox(width: 8),
                      ErpBreadcrumb(items: ['المخزن الرئيسي', 'استلام الشحنات وتدريج الصلاحيات']),
                      const Spacer(),
                      if (isDesktop) ...[
                        Container(width: 1, height: 30, color: Colors.grey.shade300, margin: const EdgeInsets.symmetric(horizontal: 12)),
                        ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              final path = await LabExportService.exportOfficialDocumentHtml(
                                filePrefix: 'shipment_receipts',
                                docTitle: 'تقرير استلام الشحنات وتدريج الصلاحيات',
                                bannerTitle: 'سجل استلام الشحنات والتشغيلات بالمخزن الرئيسي',
                                docNumber: 'RCV-${DateTime.now().year}',
                                rightColumnPairs: [
                                  MapEntry('شحنات قيد الاستلام', '$pendingShipments'),
                                  MapEntry('شحنات مدرجة بالمخزن', '$stockedShipments'),
                                ],
                                leftColumnPairs: [
                                  MapEntry('إجمالي الأصناف', '$totalItems'),
                                  MapEntry('تاريخ التقرير', SafeCast.formatDate(DateTime.now())),
                                ],
                                sections: [
                                  OfficialDocumentSection(
                                    title: 'سجل أوامر الشراء والشحنات الواردة',
                                    headers: const ['رقم الطلب', 'التاريخ', 'عدد الأصناف', 'تفاصيل التشغيلات', 'الحالة'],
                                    rows: list.map((r) {
                                      final its = (r['items'] as List?) ?? [];
                                      final detail = its.map((it) => '${it['name']} (${it['receivedQty'] ?? it['requestedQty']})').join('، ');
                                      return [
                                        (r['id'] ?? '').toString(),
                                        (r['date'] ?? '').toString(),
                                        '${its.length}',
                                        detail.isEmpty ? '-' : detail,
                                        (r['status'] ?? '').toString(),
                                      ];
                                    }).toList(),
                                    highlightLastColumnStatus: true,
                                  ),
                                ],
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('تم تصدير تقرير استلام الشحنات: $path'), backgroundColor: Colors.green),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('تعذر تصدير التقرير: $e'), backgroundColor: Colors.red),
                              );
                            }
                          },
                          icon: const Icon(Icons.download_outlined, size: 16),
                          label: const Text('تصدير', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Page Title
                        Text(
                          'أوامر الشراء المستلمة من الموردين والتدرج بالمخزن الرئيسي',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: const Color(0xFF800020)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'استلام الشحنات من الموردين، إدخال أرقام الدفعات (Batch Numbers) وتواريخ انتهاء الصلاحية، وتدريجها في المخزن الرئيسي',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 13 : 12, color: AppColors.textGray),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _showDirectSupplierBarcodeIntakeDialog(context),
                              icon: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                              label: const Text('استلام مباشر بالباركود من المورد (إدراج علاج كامل)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F6224),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // KPI Cards
                        if (isDesktop) ...[
                          Row(
                            children: [
                              Expanded(child: _buildKpiCard('في انتظار الاستلام', '$pendingShipments', Icons.local_shipping_outlined, Colors.orange, isDesktop: isDesktop)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('تم التدريج بالمخزن', '$stockedShipments', Icons.inventory_2_outlined, Colors.green, isDesktop: isDesktop)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('إجمالي الأصناف', '$totalItems', Icons.format_list_numbered, Colors.blue, isDesktop: isDesktop)),
                            ],
                          ),
                        ] else ...[
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildKpiCard('في انتظار الاستلام', '$pendingShipments', Icons.local_shipping_outlined, Colors.orange, isDesktop: isDesktop),
                              _buildKpiCard('تم التدريج بالمخزن', '$stockedShipments', Icons.inventory_2_outlined, Colors.green, isDesktop: isDesktop),
                              _buildKpiCard('إجمالي الأصناف', '$totalItems', Icons.format_list_numbered, Colors.blue, isDesktop: isDesktop),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),

                        // Shipments List/Table - Responsive
                        if (pendingShipments == 0 && list.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF7ED),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF81C784)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.check_circle_outline, color: Color(0xFF0F6224), size: 24),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'تم استلام جميع الطلبات والشحنات بنجاح — لا توجد طلبات أو شحنات معلقة بانتظار الاستلام حالياً',
                                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, color: Color(0xFF0F6224), fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (list.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.check_circle_outline, size: 48, color: const Color(0xFF0F6224).withValues(alpha: 0.7)),
                                  const SizedBox(height: 12),
                                  Text('تم استلام جميع الطلبات ولا توجد شحنات معلقة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF0F6224))),
                                  const SizedBox(height: 6),
                                  Text('جميع أوامر الشراء تمت مراجعتها واستلامها بالمخزن الرئيسي، وستظهر أي طلبات جديدة هنا فور إصدارها.', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray), textAlign: TextAlign.center),
                                ],
                              ),
                            ),
                          )
                        else if (isDesktop) ...[
                          // Desktop: DataTable style with bounded width inside horizontal scroll
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SizedBox(
                                width: (constraints.maxWidth - (horizontalPadding * 2)) < 820
                                    ? 820
                                    : (constraints.maxWidth - (horizontalPadding * 2)),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildShipmentTableRow({'id': '', 'date': '', 'status': '', 'items': []}, isHeader: true, isDesktop: true),
                                    ...list.map((req) => _buildShipmentTableRow(req, isHeader: false, isDesktop: true)).toList(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Mobile/Tablet: Card list
                          ...list.map((req) => _buildShipmentCard(req, isDesktop: isDesktop, isTablet: isTablet)).toList(),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}