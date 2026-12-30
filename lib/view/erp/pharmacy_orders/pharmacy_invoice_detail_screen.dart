import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/invoice_settlement_service.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class PharmacyInvoiceDetailScreen extends StatefulWidget {
  final Map<String, dynamic> orderData;
  final VoidCallback onBack;

  const PharmacyInvoiceDetailScreen({
    super.key,
    required this.orderData,
    required this.onBack,
  });

  @override
  State<PharmacyInvoiceDetailScreen> createState() => _PharmacyInvoiceDetailScreenState();
}

class _PharmacyInvoiceDetailScreenState extends State<PharmacyInvoiceDetailScreen> {
  late Map<String, dynamic> _currentOrder;
  final TextEditingController _searchCtrl = TextEditingController();
  String? _scanFeedback;
  bool _isScanError = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = Map<String, dynamic>.from(widget.orderData);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _dispenseOrder() async {
    final vetProv = context.read<VeterinaryProvider>();
    final orderId = _currentOrder['id'].toString();
    final liveOrder = vetProv.pharmacyOrdersList.cast<Map<String, dynamic>?>().firstWhere(
          (o) => o?['id'] == orderId,
          orElse: () => _currentOrder,
        ) ??
        _currentOrder;
    final medsList = (liveOrder['prescribedMedicines'] as List?)?.whereType<Map>().toList() ?? const [];
    if (medsList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد أدوية في الطلب — يرجى إضافة علاج واحد على الأقل قبل الصرف'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final netTotal = SafeCast.toDouble(liveOrder['grandTotal']);
    final grossWithVat = SafeCast.roundMoney(netTotal * 1.15);
    final linkedInvIdPre = liveOrder['linkedInvoiceId']?.toString();
    final linkedInvPre = (linkedInvIdPre != null && linkedInvIdPre.isNotEmpty)
        ? vetProv.findInvoiceById(linkedInvIdPre)
        : null;
    final bool isAlreadyPaidAtReception = linkedInvPre?['paymentStatus']?.toString() == 'مدفوعة';
    final int totalUnits = medsList.fold<int>(0, (s, m) => s + SafeCast.toInt(m['qty'], 1));
    final int scannedUnits = medsList.fold<int>(0, (s, m) => s + SafeCast.toInt(m['scannedQty']).clamp(0, SafeCast.toInt(m['qty'], 1)));
    final activeScanner = vetProv.getActiveScannerForDepartment('pharmacy');
    final bool scannerRequiresVerification = activeScanner?['requireScanOnDispense'] == true;
    bool bypassBarcodeCheck = !scannerRequiresVerification || scannedUnits >= totalUnits;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: const Text('تأكيد صرف الأدوية بالباركود وخصم المخزون', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الطلب: $orderId — ${liveOrder['clientName'] ?? ''}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                const SizedBox(height: 6),
                Text('الصافي: ${netTotal.toStringAsFixed(2)} ر.س | شامل الضريبة (15%): ${grossWithVat.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.primary)),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scannedUnits >= totalUnits ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: scannedUnits >= totalUnits ? const Color(0xFF86EFAC) : Colors.amber.shade400,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تحقق قارئ الباركود: تم مسح $scannedUnits من إجمالي $totalUnits عبوة/وحدة',
                        style: TextStyle(
                          fontFamily: 'TajawalB',
                          fontSize: 11.5,
                          color: scannedUnits >= totalUnits ? const Color(0xFF15803D) : Colors.brown.shade900,
                        ),
                      ),
                      if (scannedUnits < totalUnits && scannerRequiresVerification) ...[
                        const SizedBox(height: 4),
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: bypassBarcodeCheck,
                          onChanged: (v) => setModalState(() => bypassBarcodeCheck = v ?? false),
                          title: const Text('تجاوز قيد الباركود (تلف ملصق العبوة)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isAlreadyPaidAtReception ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isAlreadyPaidAtReception ? const Color(0xFF86EFAC) : const Color(0xFF93C5FD),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isAlreadyPaidAtReception ? Icons.verified_rounded : Icons.point_of_sale_rounded,
                        size: 18,
                        color: isAlreadyPaidAtReception ? const Color(0xFF15803D) : const Color(0xFF1D4ED8),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAlreadyPaidAtReception
                              ? 'الفاتورة مسددة مسبقاً في الاستقبال — سيتم صرف الأدوية وخصم المخزون فقط.'
                              : 'التحصيل المالي يتم عبر الاستقبال فقط — سيتم صرف الأدوية وخصم المخزون وإحالة الفاتورة للاستقبال للتحصيل.',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 11.5,
                            color: isAlreadyPaidAtReception ? const Color(0xFF15803D) : const Color(0xFF1E3A8A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('تأكيد الصرف والخصم من المخزون'),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    final accProv = context.read<AccountingProvider>();

    if (accProv.isPeriodClosed(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الفترة المحاسبية الحالية مغلقة؛ لا يمكن صرف الطلب أو ترحيل القيد المحاسبي'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final result = vetProv.dispensePharmacyOrder(
      orderId,
      requireBarcodeVerification: scannerRequiresVerification && !bypassBarcodeCheck,
      scannerId: activeScanner?['id']?.toString(),
    );
    if (result['ok'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error']?.toString() ?? 'تعذر صرف الفاتورة'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final totalSales = SafeCast.toDouble(result['totalSales']);
    final totalCogs = SafeCast.toDouble(result['totalCogs']);
    final clientName = (result['clientName'] ?? 'عميل الصيدلية').toString();
    final linkedInvId = result['linkedInvoiceId']?.toString();
    final linkedPayStatus = result['linkedInvoicePaymentStatus']?.toString();
    final bool alreadyPaidInvoice = linkedPayStatus == 'مدفوعة';

    try {
      if (totalSales > 0) {
        final revenueAlreadyPosted = accProv.hasSalesRevenueEntryForReference(
          invoiceId: linkedInvId,
          orderId: orderId,
        );
        if (alreadyPaidInvoice && revenueAlreadyPosted) {
          // الفاتورة مسددة مسبقاً وقيد الإيراد مرحّل بالفعل — نرحل تكلفة البضاعة المباعة فقط بدون تكرار الإيراد
          if (totalCogs > 0) {
            accProv.recordPharmacySaleEntry(
              orderId: orderId,
              clientName: clientName,
              totalInclusiveOrNet: totalSales,
              includesVat: false,
              cogsAmount: totalCogs,
              paymentMethod: 'آجل',
              isPaid: true,
              cogsOnly: true,
              createdBy: 'صيدلي الفرع',
            );
          }
        } else {
          // ترحيل استحقاق مبيعات الصيدلية والضريبة والتكلفة (بدون سند قبض؛ إذا كان العميل قد سدد مسبقاً بالاستقبال يتقاصّ مع قيد التحصيل تلقائياً)
          accProv.recordPharmacySaleEntry(
            orderId: orderId,
            clientName: clientName,
            totalInclusiveOrNet: totalSales,
            includesVat: false,
            cogsAmount: totalCogs,
            paymentMethod: 'آجل',
            isPaid: false,
            createdBy: 'صيدلي الفرع',
          );
          if (linkedInvId != null && linkedInvId.isNotEmpty) {
            vetProv.markInvoiceCompletedAction(
              linkedInvId,
              alreadyPaidInvoice
                  ? 'تم صرف الأدوية من الصيدلية ($orderId) (مسددة في الاستقبال)'
                  : 'تم صرف الأدوية من الصيدلية ($orderId) — جاهزة للتحصيل في الاستقبال',
              finalizeWorkflow: true,
            );
          }
        }
      }
      setState(() {
        _currentOrder['status'] = 'تم الصرف';
        _currentOrder['paymentStatus'] = alreadyPaidInvoice ? 'مدفوعة' : (linkedPayStatus ?? 'غير مدفوعة');
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            alreadyPaidInvoice
                ? 'تم صرف الأدوية وخصم المخزون وترحيل تكلفة المبيعات (الفاتورة محصّلة مسبقاً في الاستقبال)'
                : 'تم صرف الأدوية وخصم المخزون بنجاح — الفاتورة جاهزة للتحصيل في الاستقبال',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم خصم المخزون مع تنبيه مالي: ${e.toString().replaceAll("Exception: ", "")}'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _cancelOrder() async {
    final orderId = _currentOrder['id'].toString();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('تأكيد إلغاء طلب الصيدلية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
          content: Text('هل تريد إلغاء الطلب $orderId وإرجاع أي كميات منصرفة وعكس القيود؟'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('تراجع')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800020), foregroundColor: Colors.white),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('تأكيد الإلغاء'),
            ),
          ],
        ),
      ),
    );
    if (confirm != true || !mounted) return;

    try {
      final credit = InvoiceSettlementService(
        auth: context.read<AuthProvider>(),
        veterinary: context.read<VeterinaryProvider>(),
        accounting: context.read<AccountingProvider>(),
        financial: context.read<FinancialProvider>(),
        lab: context.read<LabProvider>(),
      ).cancelPharmacyOrder(orderId);
      setState(() {
        _currentOrder['status'] = 'ملغاة';
        _currentOrder['paymentStatus'] = 'ملغاة';
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(credit > 0
            ? 'تم إلغاء الطلب وإضافة ${credit.toStringAsFixed(2)} ر.س إلى رصيد العميل الدائن'
            : 'تم إلغاء طلب الصيدلية وتسوية المخزون والقيود المرتبطة'),
        backgroundColor: Colors.green,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showAddOrEditMedicineDialog({
    required String orderId,
    Map<String, dynamic>? existingMed,
    int? editIndex,
  }) async {
    final vetProv = context.read<VeterinaryProvider>();
    final bool isEdit = existingMed != null && editIndex != null;

    // تجميع الأصناف المتاحة من مخزون الصيدلية ودليل الأدوية
    final List<Map<String, dynamic>> catalog = [];
    final Set<String> seen = {};
    void addEntry(Map<String, dynamic> src) {
      final nm = (src['name'] ?? '').toString().trim();
      if (nm.isEmpty) return;
      final key = nm.toLowerCase();
      if (seen.contains(key)) return;
      seen.add(key);
      final barcode = (src['barcode'] ?? '').toString().trim();
      final sku = (src['sku'] ?? '').toString().trim();
      final price = SafeCast.toDouble(src['salePrice'] ?? src['price'] ?? src['unitPrice'], 50.0);
      final avail = vetProv.getPharmacyAvailableQty(nm, barcode: barcode, sku: sku);
      catalog.add({
        'name': nm,
        'sku': sku,
        'barcode': barcode,
        'unitPrice': price > 0 ? price : 50.0,
        'availableQty': avail,
      });
    }

    for (final item in vetProv.pharmacyInventoryList) {
      addEntry(item);
    }
    for (final prod in vetProv.activePharmacyProductsList) {
      addEntry(prod);
    }
    if (isEdit) {
      final curName = (existingMed['name'] ?? '').toString().trim();
      if (curName.isNotEmpty && !seen.contains(curName.toLowerCase())) {
        catalog.insert(0, {
          'name': curName,
          'sku': (existingMed['sku'] ?? '').toString(),
          'barcode': (existingMed['barcode'] ?? '').toString(),
          'unitPrice': SafeCast.toDouble(existingMed['unitPrice'], 50.0),
          'availableQty': vetProv.getPharmacyAvailableQty(
            curName,
            barcode: existingMed['barcode']?.toString(),
            sku: existingMed['sku']?.toString(),
          ),
        });
      }
    }

    String? selectedName = isEdit
        ? (existingMed['name'] ?? '').toString()
        : (catalog.isNotEmpty ? catalog.first['name'].toString() : null);
    Map<String, dynamic>? selectedCatalog = catalog.cast<Map<String, dynamic>?>().firstWhere(
          (c) => c?['name'] == selectedName,
          orElse: () => catalog.isNotEmpty ? catalog.first : null,
        );

    final qtyCtrl = TextEditingController(
      text: isEdit ? '${SafeCast.toInt(existingMed['qty'], 1)}' : '1',
    );
    final priceCtrl = TextEditingController(
      text: isEdit
          ? SafeCast.toDouble(existingMed['unitPrice'], 50.0).toStringAsFixed(2)
          : SafeCast.toDouble(selectedCatalog?['unitPrice'], 50.0).toStringAsFixed(2),
    );
    final dosageCtrl = TextEditingController(
      text: isEdit ? (existingMed['dosageInstructions'] ?? '').toString() : '',
    );
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (dlgCtx, setModalState) {
            final qtyVal = int.tryParse(qtyCtrl.text.trim()) ?? 0;
            final priceVal = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
            final lineNet = SafeCast.roundMoney((qtyVal > 0 ? qtyVal : 0) * (priceVal > 0 ? priceVal : 0));
            final availQty = SafeCast.toInt(selectedCatalog?['availableQty']);

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              title: Row(
                children: [
                  Icon(
                    isEdit ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded,
                    color: const Color(0xFF0F6224),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEdit ? 'تعديل علاج في الفاتورة' : 'إضافة علاج جديد للفاتورة',
                      style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (catalog.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: selectedName,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'اختر الدواء / الصنف من الصيدلية',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: catalog
                              .map((c) => DropdownMenuItem<String>(
                                    value: c['name'].toString(),
                                    child: Text(
                                      '${c['name']} — متاح: ${c['availableQty']} | ${SafeCast.toDouble(c['unitPrice']).toStringAsFixed(0)} ر.س',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            final match = catalog.firstWhere((c) => c['name'] == v);
                            setModalState(() {
                              selectedName = v;
                              selectedCatalog = match;
                              priceCtrl.text = SafeCast.toDouble(match['unitPrice']).toStringAsFixed(2);
                              errorMsg = null;
                            });
                          },
                        )
                      else
                        const Text(
                          'لا توجد أصناف مسجلة في الصيدلية حالياً',
                          style: TextStyle(fontFamily: 'TajawalR', color: Colors.red, fontSize: 12),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: qtyCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setModalState(() => errorMsg = null),
                              decoration: const InputDecoration(
                                labelText: 'الكمية',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => setModalState(() => errorMsg = null),
                              decoration: const InputDecoration(
                                labelText: 'سعر الوحدة (ر.س)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (qtyVal > availQty && selectedCatalog != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'تنبيه: الكمية المطلوبة ($qtyVal) أكبر من الرصيد المتاح بالصيدلية ($availQty)',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.orange),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: dosageCtrl,
                        decoration: const InputDecoration(
                          labelText: 'تعليمات الجرعة والاستخدام (اختياري)',
                          hintText: 'مثال: 5 مل مرتين يومياً لمدة 5 أيام',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF86EFAC)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('إجمالي البند (قبل الضريبة):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                            Text(
                              '${lineNet.toStringAsFixed(2)} ر.س',
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13.5, color: Color(0xFF15803D)),
                            ),
                          ],
                        ),
                      ),
                      if (errorMsg != null) ...[
                        const SizedBox(height: 8),
                        Text(errorMsg!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red)),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                  icon: Icon(isEdit ? Icons.save_outlined : Icons.add, size: 16),
                  label: Text(isEdit ? 'حفظ التعديل وتحديث الفاتورة' : 'إضافة للفاتورة'),
                  onPressed: () {
                    if (selectedName == null || selectedName!.trim().isEmpty) {
                      setModalState(() => errorMsg = 'يرجى اختيار الدواء');
                      return;
                    }
                    final q = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                    final p = double.tryParse(priceCtrl.text.trim()) ?? -1;
                    if (q <= 0 || p < 0) {
                      setModalState(() => errorMsg = 'يرجى إدخال كمية وسعر صحيحين');
                      return;
                    }
                    final Map<String, dynamic> res;
                    if (isEdit) {
                      res = vetProv.updateMedicineInPharmacyOrder(
                        orderId,
                        editIndex,
                        name: selectedName!,
                        sku: (selectedCatalog?['sku'] ?? '').toString(),
                        barcode: (selectedCatalog?['barcode'] ?? '').toString(),
                        qty: q,
                        unitPrice: p,
                        dosageInstructions: dosageCtrl.text.trim(),
                      );
                    } else {
                      res = vetProv.addMedicineToPharmacyOrder(orderId, {
                        'name': selectedName!,
                        'sku': (selectedCatalog?['sku'] ?? '').toString(),
                        'barcode': (selectedCatalog?['barcode'] ?? '').toString(),
                        'qty': q,
                        'unitPrice': p,
                        'total': SafeCast.roundMoney(q * p),
                        'dosageInstructions': dosageCtrl.text.trim(),
                      });
                    }
                    if (res['ok'] != true) {
                      setModalState(() => errorMsg = res['error']?.toString() ?? 'تعذر حفظ التعديل');
                      return;
                    }
                    Navigator.of(ctx).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEdit
                              ? 'تم تعديل العلاج ($selectedName) وتحديث الفاتورة المرتبطة بنجاح'
                              : 'تمت إضافة العلاج ($selectedName) وتحديث الفاتورة المرتبطة بنجاح',
                        ),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
    qtyCtrl.dispose();
    priceCtrl.dispose();
    dosageCtrl.dispose();
  }

  Future<void> _confirmDeleteMedicine(String orderId, int medIndex, String medName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('تأكيد حذف علاج من الفاتورة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
          content: Text(
            'هل تريد حذف العلاج «$medName» من طلب الصيدلية وتحديث إجمالي الفاتورة؟',
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('تراجع')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800020), foregroundColor: Colors.white),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('حذف العلاج'),
            ),
          ],
        ),
      ),
    );
    if (confirm != true || !mounted) return;
    final res = context.read<VeterinaryProvider>().removeMedicineFromPharmacyOrder(orderId, medIndex);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res['ok'] == true
              ? 'تم حذف العلاج «$medName» وتحديث الفاتورة بنجاح'
              : (res['error']?.toString() ?? 'تعذر حذف العلاج'),
        ),
        backgroundColor: res['ok'] == true ? const Color(0xFF0F6224) : Colors.red,
      ),
    );
  }

  void _transferTo(String destination) {
    final linkedInv = _currentOrder['linkedInvoiceId']?.toString();
    if (linkedInv != null && linkedInv.isNotEmpty) {
      context.read<VeterinaryProvider>().markInvoiceCompletedAction(
        linkedInv,
        'تم توجيه الطلب من الصيدلية إلى $destination',
        finalizeWorkflow: false,
      );
    }
    setState(() {
      _currentOrder['transferredTo'] = destination;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تسجيل تحويل الحالة إلى $destination بنجاح'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final liveOrder = vetProv.pharmacyOrdersList.cast<Map<String, dynamic>?>().firstWhere(
          (o) => o?['id'] == _currentOrder['id'],
          orElse: () => null,
        );
    final activeOrder = liveOrder ?? _currentOrder;
    final String status = (activeOrder['status'] ?? 'قيد الانتظار').toString();
    final bool isEditable = status != 'تم الصرف' && status != 'ملغاة';

    final vitals = (_currentOrder['vitals'] as List? ?? []);
    final operations = (_currentOrder['medicalOperations'] as List? ?? []);
    final labTests = (_currentOrder['labTests'] as List? ?? []);
    final medicines = (activeOrder['prescribedMedicines'] as List? ?? []);

    final query = _searchCtrl.text.trim().toLowerCase();
    final filteredVitals = query.isEmpty
        ? vitals
        : vitals.where((v) => '${v['name']} ${v['val']} ${v['id']}'.toLowerCase().contains(query)).toList();
    final filteredOps = query.isEmpty
        ? operations
        : operations.where((op) => '${op['name']} ${op['status']} ${op['id']}'.toLowerCase().contains(query)).toList();
    final filteredTests = query.isEmpty
        ? labTests
        : labTests.where((t) => t.toString().toLowerCase().contains(query)).toList();
    final filteredMeds = query.isEmpty
        ? medicines
        : medicines
            .where((m) => '${m['name']} ${m['sku'] ?? ''} ${m['barcode'] ?? ''} ${m['mixtureName'] ?? ''}'.toLowerCase().contains(query))
            .toList();
    final double medsNetTotal = SafeCast.toDouble(activeOrder['grandTotal']);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Bar with Actions matching Screenshot 1
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              width: double.infinity,
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                        onPressed: widget.onBack,
                      ),
                      const Flexible(
                        child: ErpBreadcrumb(items: ['الصيدلية', 'طلبات الشراء', 'تفاصيل الفاتورة']),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Top Action Buttons
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: !isEditable ? null : _dispenseOrder,
                        child: const Text('صرف الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800020),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: status == 'ملغاة' ? null : _cancelOrder,
                        child: const Text('إلغاء الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () => _transferTo('العيادة / الطبيب'),
                        child: const Text('توجه للطبيب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () => _transferTo('المعمل'),
                        child: const Text('توجه للمعمل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () => _transferTo('الاستقبال'),
                        child: const Text('توجه للإستقبال', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      ),
                      Container(
                        width: 170,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                          decoration: InputDecoration(
                            hintText: 'بحث في بنود الطلب...',
                            hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                            prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.textGray),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.clear, size: 14, color: AppColors.textGray),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 6),
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final linkedInvId = activeOrder['linkedInvoiceId']?.toString();
                          final linkedInv = (linkedInvId != null && linkedInvId.isNotEmpty)
                              ? vetProv.findInvoiceById(linkedInvId)
                              : null;
                          final subTotal = linkedInv != null
                              ? SafeCast.toDouble(linkedInv['subtotal'])
                              : medsNetTotal;
                          final vat = linkedInv != null
                              ? SafeCast.toDouble(linkedInv['taxAmount'])
                              : SafeCast.roundMoney(subTotal * 0.15);
                          final grandTotal = linkedInv != null
                              ? SafeCast.toDouble(linkedInv['grandTotal'])
                              : SafeCast.roundMoney(subTotal + vat);
                          final orderId = activeOrder['id']?.toString() ?? 'PHARM-001';
                          final exportItems = linkedInv != null && linkedInv['items'] is List
                              ? (linkedInv['items'] as List)
                              : medicines;
                          final path = await LabExportService.exportTaxInvoiceHtml({
                            'id': linkedInvId ?? orderId,
                            'date': activeOrder['date']?.toString() ?? '',
                            'clientName': activeOrder['clientName']?.toString() ?? '-',
                            'phone': activeOrder['phone']?.toString() ?? '-',
                            'animalName': activeOrder['animalName']?.toString() ?? '-',
                            'species': activeOrder['species']?.toString() ?? '-',
                            'region': ClinicIdentity.mainCity,
                            'barcode': activeOrder['bookingNo']?.toString() ?? orderId,
                            'animalScope': activeOrder['animalScope']?.toString() ?? 'single',
                            'headCount': SafeCast.toInt(activeOrder['headCount'], 1),
                            'scopeLabel': activeOrder['scopeLabel']?.toString(),
                            'serviceType': 'صرف أدوية وعلاجات صيدلانية',
                            'subtotal': subTotal,
                            'discount': 0.0,
                            'taxAmount': vat,
                            'grandTotal': grandTotal,
                            'status': status,
                            'items': exportItems,
                          });
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم تصدير فاتورة الصيدلية الرسمية (PDF/Print): $path'),
                              backgroundColor: const Color(0xFF0F6224),
                            ),
                          );
                        },
                        icon: const Icon(Icons.picture_as_pdf, size: 14),
                        label: const Text('طباعة Pdf', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800020),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 860;
                  final mainColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((activeOrder['linkedInvoiceId'] ?? '').toString().isNotEmpty) ...[
                        ServicePendingAlertsBanner(
                          invoiceId: activeOrder['linkedInvoiceId'].toString(),
                          highlightStageKey: 'pharmacy',
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Invoice ID Header Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('ID : ${activeOrder['id']}  ($status)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 2),
                                Text('Date : ${activeOrder['date'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: const [
                                      Text(
                                        ClinicIdentity.nameAr,
                                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        ClinicIdentity.nameEn,
                                        style: TextStyle(fontSize: 10, color: Colors.grey),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                                  child: const Icon(Icons.pets, color: Color(0xFF800020), size: 20),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section 1: علامات حيوية أولية
                      _buildSectionContainer(
                        title: 'علامات حيوية أولية :',
                        badgeText: '${filteredVitals.length}',
                        child: filteredVitals.isEmpty
                            ? const Text('لا توجد علامات حيوية مطابقة', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 12))
                            : Table(
                                border: TableBorder.all(color: Colors.grey.shade200),
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(3),
                                  2: FlexColumnWidth(2),
                                  3: FlexColumnWidth(2),
                                },
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(color: Colors.grey.shade50),
                                    children: const [
                                      Padding(padding: EdgeInsets.all(8), child: Text('الرقم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('الكشف الأولي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('قراءة الجهاز', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('الوحدة القياسية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                    ],
                                  ),
                                  ...filteredVitals.map(
                                    (v) => TableRow(
                                      children: [
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${v['id'] ?? '-'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${v['name'] ?? '-'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${v['val'] ?? '-'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${v['unit'] ?? '-'}')),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),

                      const SizedBox(height: 16),

                      // Section 2: التشخيص الطبي
                      _buildSectionContainer(
                        title: 'التشخيص الطبي :',
                        badgeText: (activeOrder['diagnosis'] ?? '').toString().trim().isNotEmpty ? '1' : '0',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('نوع الكشف :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF800020))),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAFAFA),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                (activeOrder['diagnosis'] ?? 'لا يوجد تشخيص مدون.').toString(),
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (filteredTests.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSectionContainer(
                          title: 'التحاليل المخبرية المرتبطة :',
                          badgeText: '${filteredTests.length}',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: filteredTests
                                .map((t) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Text('• ${t is Map ? (t['name'] ?? t['testCategory'] ?? t) : t}',
                                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                    ))
                                .toList(),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Section 3: عملية طبية
                      _buildSectionContainer(
                        title: 'عملية طبية :',
                        badgeText: '${filteredOps.length}',
                        child: filteredOps.isEmpty
                            ? const Text('لا توجد عمليات طبية مطلوبة', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 12))
                            : Table(
                                border: TableBorder.all(color: Colors.grey.shade200),
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(color: Colors.grey.shade50),
                                    children: const [
                                      Padding(padding: EdgeInsets.all(8), child: Text('الرقم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('نوع العملية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('تاريخ العملية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('التكلفة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('حالة العملية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                    ],
                                  ),
                                  ...filteredOps.map(
                                    (op) => TableRow(
                                      children: [
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${op['id'] ?? '-'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${op['name'] ?? '-'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${op['date'] ?? '-'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${op['cost'] ?? '0'}')),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${op['status'] ?? '-'}', style: const TextStyle(color: Colors.green))),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),

                      const SizedBox(height: 16),

                      // Section 4: الأدوية والعلاجات الموصوفة والمخلوطة للصرف بالباركود من الصيدلية
                      _buildSectionContainer(
                        title: 'الأدوية والمستحضرات المطلوبة للشراء والصرف بالباركود :',
                        badgeText: '${medsNetTotal.toStringAsFixed(2)} ر.س',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text('باركود الطلب:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray)),
                                    BarcodeBadgeWidget(
                                      barcode: (activeOrder['prescriptionBarcode'] ?? 'RX-${activeOrder['id']}').toString(),
                                      compact: true,
                                    ),
                                  ],
                                ),
                                if (isEditable)
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0F6224),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onPressed: () => _showAddOrEditMedicineDialog(
                                      orderId: activeOrder['id'].toString(),
                                    ),
                                    icon: const Icon(Icons.add_circle_outline, size: 16),
                                    label: const Text('إضافة علاج للفاتورة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                  ),
                              ],
                            ),
                            if (isEditable) ...[
                              const SizedBox(height: 10),
                              BarcodeScanBar(
                                department: 'pharmacy',
                                hintText: 'مرّر قارئ الباركود على علبة الدواء للتحقق والخصم من المخزون...',
                                quickPickLabel: 'مسح أدوية هذا الطلب بالباركود :',
                                quickPickItems: medicines
                                    .whereType<Map>()
                                    .map((m) => {
                                          'name': '${m['name']} (${SafeCast.toInt(m['scannedQty'])} / ${SafeCast.toInt(m['qty'], 1)})',
                                          'barcode': (m['barcode'] ?? '').toString(),
                                          'sku': (m['sku'] ?? '').toString(),
                                        })
                                    .toList(),
                                onScanned: (code) {
                                  final res = vetProv.scanMedicineForPharmacyOrder(
                                    activeOrder['id'].toString(),
                                    code,
                                  );
                                  setState(() {
                                    if (res['ok'] == true) {
                                      _scanFeedback =
                                          'تمت مطابقة "${res['medicineName']}" (${res['scannedQty']} / ${res['requiredQty']}) عبر ${res['scannerName']}';
                                      _isScanError = false;
                                    } else {
                                      _scanFeedback = res['error']?.toString() ?? 'تعذرت قراءة الباركود';
                                      _isScanError = true;
                                    }
                                  });
                                },
                              ),
                              if (_scanFeedback != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: _isScanError ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _isScanError ? const Color(0xFFFCA5A5) : const Color(0xFF86EFAC),
                                    ),
                                  ),
                                  child: Text(
                                    _scanFeedback!,
                                    style: TextStyle(
                                      fontFamily: 'TajawalM',
                                      fontSize: 11.5,
                                      color: _isScanError ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(height: 12),
                            if (filteredMeds.isEmpty)
                              const Text('لا توجد أدوية مطابقة بالفاتورة حالياً', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 12))
                            else
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minWidth: 760),
                                  child: Table(
                                    border: TableBorder.all(color: Colors.grey.shade200),
                                    columnWidths: const {
                                      0: FixedColumnWidth(36),
                                      1: FixedColumnWidth(190),
                                      2: FixedColumnWidth(124),
                                      3: FixedColumnWidth(62),
                                      4: FixedColumnWidth(110),
                                      5: FixedColumnWidth(68),
                                      6: FixedColumnWidth(76),
                                      7: FixedColumnWidth(84),
                                    },
                                    children: [
                                      TableRow(
                                        decoration: BoxDecoration(color: Colors.grey.shade50),
                                        children: const [
                                          Padding(padding: EdgeInsets.all(8), child: Text('م', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('اسم الدواء / الخلطة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('الباركود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('المطلوب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('مسح الباركود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('بالمخزون', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('تحكم الصيدلي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textGray))),
                                        ],
                                      ),
                                      ...filteredMeds.asMap().entries.map((e) {
                                        final m = e.value as Map;
                                        final realIdx = medicines.indexOf(e.value);
                                        final medName = (m['name'] ?? '-').toString();
                                        final medBarcode = (m['barcode'] ?? '').toString();
                                        final reqQty = SafeCast.toInt(m['qty']);
                                        final scannedQty = SafeCast.toInt(m['scannedQty']);
                                        final availQty = vetProv.getPharmacyAvailableQty(
                                          medName,
                                          barcode: medBarcode,
                                          sku: m['sku']?.toString(),
                                        );
                                        final verified = reqQty > 0 && scannedQty >= reqQty;
                                        final isMixture = m['isMixture'] == true;
                                        final mixTitle = (m['mixtureName'] ?? '').toString();
                                        final dosage = (m['dosageInstructions'] ?? '').toString();
                                        final shortStock = availQty < reqQty && reqQty > 0;

                                        return TableRow(
                                          children: [
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${e.key + 1}')),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    medName,
                                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold),
                                                  ),
                                                  if (isMixture || mixTitle.isNotEmpty)
                                                    Text(
                                                      mixTitle.isNotEmpty ? 'خلطة: $mixTitle' : 'خلطة علاجية',
                                                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: AppColors.primary),
                                                    ),
                                                  if (dosage.isNotEmpty)
                                                    Text(
                                                      dosage,
                                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: medBarcode.isNotEmpty
                                                  ? BarcodeBadgeWidget(barcode: medBarcode, compact: true)
                                                  : const Text('-', style: TextStyle(fontSize: 11, color: AppColors.textGray)),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Text('$reqQty', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(6),
                                              child: Wrap(
                                                spacing: 4,
                                                runSpacing: 4,
                                                crossAxisAlignment: WrapCrossAlignment.center,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: verified ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      '$scannedQty / $reqQty',
                                                      style: TextStyle(
                                                        fontFamily: 'TajawalB',
                                                        fontSize: 10.5,
                                                        color: verified ? const Color(0xFF15803D) : AppColors.textDark,
                                                      ),
                                                    ),
                                                  ),
                                                  if (isEditable && !verified && medBarcode.isNotEmpty)
                                                    Tooltip(
                                                      message: 'مسح وحدة بالباركود',
                                                      child: InkWell(
                                                        borderRadius: BorderRadius.circular(6),
                                                        onTap: () {
                                                          final res = vetProv.scanMedicineForPharmacyOrder(
                                                            activeOrder['id'].toString(),
                                                            medBarcode,
                                                          );
                                                          setState(() {
                                                            if (res['ok'] == true) {
                                                              _scanFeedback = 'تم مسح "$medName" (${res['scannedQty']} / ${res['requiredQty']})';
                                                              _isScanError = false;
                                                            } else {
                                                              _scanFeedback = res['error']?.toString();
                                                              _isScanError = true;
                                                            }
                                                          });
                                                        },
                                                        child: const Padding(
                                                          padding: EdgeInsets.all(4),
                                                          child: Icon(Icons.qr_code_scanner_rounded, size: 16, color: AppColors.primary),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Text(
                                                '$availQty',
                                                style: TextStyle(
                                                  fontFamily: 'TajawalB',
                                                  fontSize: 12,
                                                  color: shortStock ? Colors.red : const Color(0xFF15803D),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Text(
                                                '${SafeCast.toDouble(m['total']).toStringAsFixed(2)}',
                                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                                              child: isEditable && realIdx != -1
                                                  ? Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Tooltip(
                                                          message: 'تعديل العلاج / الكمية',
                                                          child: InkWell(
                                                            borderRadius: BorderRadius.circular(6),
                                                            onTap: () => _showAddOrEditMedicineDialog(
                                                              orderId: activeOrder['id'].toString(),
                                                              existingMed: Map<String, dynamic>.from(m),
                                                              editIndex: realIdx,
                                                            ),
                                                            child: const Padding(
                                                              padding: EdgeInsets.all(4),
                                                              child: Icon(Icons.edit_outlined, size: 17, color: Color(0xFF1D4ED8)),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Tooltip(
                                                          message: 'حذف العلاج من الفاتورة',
                                                          child: InkWell(
                                                            borderRadius: BorderRadius.circular(6),
                                                            onTap: () => _confirmDeleteMedicine(
                                                              activeOrder['id'].toString(),
                                                              realIdx,
                                                              medName,
                                                            ),
                                                            child: const Padding(
                                                              padding: EdgeInsets.all(4),
                                                              child: Icon(Icons.delete_outline, size: 17, color: Colors.red),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : const Center(
                                                      child: Text('-', style: TextStyle(fontSize: 11, color: AppColors.textGray)),
                                                    ),
                                            ),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );

                  final sidebarCard = Container(
                    width: isWide ? 280 : double.infinity,
                    margin: isWide ? const EdgeInsets.only(top: 20, left: 20, bottom: 20) : EdgeInsets.zero,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'بيانات الزيارة الحالية :',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                        ),
                        const SizedBox(height: 12),
                        const Text('العميل :', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF800020))),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                              child: const Icon(Icons.person, color: Color(0xFF800020), size: 20),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text((activeOrder['clientName'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text((activeOrder['phone'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              flex: 0,
                              child: Text('رقم الحجز : ${activeOrder['bookingNo'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green)),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        const Text('الحيوان / القطيع :', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF800020))),
                        const SizedBox(height: 4),
                        Builder(
                          builder: (_) {
                            final profile = VeterinaryProvider.resolveVisitPatientProfile(
                              activeOrder,
                              vetProv: vetProv,
                            );
                            final bool isHerd = profile['isHerd'] == true;
                            final String sp = profile['species'].toString();
                            final String br = profile['breed'].toString();
                            final String bd = profile['birthDate'].toString();
                            final String age = profile['age'].toString();
                            final String wt = profile['weight'].toString();
                            final String col = profile['color'].toString();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: Colors.grey.shade200,
                                      child: Icon(
                                        isHerd ? Icons.groups_rounded : Icons.pets,
                                        color: Colors.black87,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        profile['animalName'].toString(),
                                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)),
                                      child: Text(
                                        activeOrder['scopeLabel']?.toString() ?? profile['scopeLabel'].toString(),
                                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow('الفصيلة :', sp),
                                if (br.isNotEmpty && br != 'غير محدد') _buildInfoRow('السلالة :', br),
                                if (isHerd) _buildInfoRow('عدد الرؤوس :', '${profile['headCount']} رأس'),
                                if (!isHerd || (bd.isNotEmpty && bd != '-')) _buildInfoRow('تاريخ الولادة :', bd.isNotEmpty ? bd : '-'),
                                _buildInfoRow('العمر / التكوين :', age.isNotEmpty ? age : '-'),
                                if (!isHerd || (wt.isNotEmpty && wt != '-')) _buildInfoRow('الوزن :', wt.isNotEmpty ? wt : '-'),
                                if (!isHerd || (col.isNotEmpty && col != '-')) _buildInfoRow('اللون :', col.isNotEmpty ? col : '-'),
                                _buildInfoRow('الحساسية :', (activeOrder['allergies'] ?? 'لا يوجد').toString()),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: mainColumn,
                          ),
                        ),
                        SingleChildScrollView(child: sidebarCard),
                      ],
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sidebarCard,
                        const SizedBox(height: 16),
                        mainColumn,
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required String badgeText,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF800020))),
          const SizedBox(height: 2),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(value, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark)),
          ),
        ],
      ),
    );
  }
}
