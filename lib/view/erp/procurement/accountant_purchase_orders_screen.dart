import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class AccountantPurchaseOrdersScreen extends StatefulWidget {
  final VoidCallback onBack;

  const AccountantPurchaseOrdersScreen({super.key, required this.onBack});

  @override
  State<AccountantPurchaseOrdersScreen> createState() => _AccountantPurchaseOrdersScreenState();
}

class _AccountantPurchaseOrdersScreenState extends State<AccountantPurchaseOrdersScreen> {
  String _selectedFilter = 'الكل';
  final TextEditingController _searchCtrl = TextEditingController();
  final List<String> _filters = [
    'الكل',
    'تم الاعتماد - تحويل للمحاسب',
    'تم إصدار أمر الشراء (PO)',
    'تم استلام الشحنة وتدريجها',
    'مرفوض',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  double _calculatePoSubtotal(Map<String, dynamic> po) {
    final items = (po['items'] as List?) ?? [];
    return items.fold<double>(0.0, (sum, item) {
      final qty = SafeCast.toDouble(item['requestedQty']);
      final cost = SafeCast.toDouble(item['purchaseCost']);
      return sum + (qty * cost);
    });
  }

  double _poTaxRate(Map<String, dynamic> po) =>
      po['taxRate'] != null ? SafeCast.toDouble(po['taxRate']) : 0.15;

  String _extractSuppliersLabel(Map<String, dynamic> po) {
    final items = (po['items'] as List?) ?? [];
    final names = items
        .map((e) => (e['supplier'] ?? '').toString().trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    if (names.isEmpty) return 'غير محدد';
    return names.join(' / ');
  }

  Color _statusColor(String status) {
    if (status == 'تم الاعتماد - تحويل للمحاسب') return Colors.orange.shade800;
    if (status == 'تم إصدار أمر الشراء (PO)') return Colors.blue.shade700;
    if (status == 'تم استلام الشحنة وتدريجها') return Colors.green.shade700;
    if (status == 'مرفوض') return Colors.red;
    return AppColors.textGray;
  }

  Future<void> _exportPoPdf(BuildContext context, Map<String, dynamic> po) async {
    final items = (po['items'] as List?) ?? [];
    final subtotal = _calculatePoSubtotal(po);
    final taxRate = _poTaxRate(po);
    final vat = SafeCast.roundMoney(subtotal * taxRate);
    final grand = SafeCast.roundMoney(subtotal + vat);
    final poNumber = (po['poNumber'] ?? po['id'] ?? 'PO').toString();
    try {
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'purchase_order',
        docTitle: 'أمر شراء رسمي - $poNumber',
        bannerTitle: 'أمر شراء رسمي - Purchase Order ($poNumber)',
        docNumber: poNumber,
        rightColumnPairs: [
          MapEntry('رقم أمر الشراء', poNumber),
          MapEntry('رقم الطلب', (po['id'] ?? '-').toString()),
          MapEntry('الموردون', _extractSuppliersLabel(po)),
        ],
        leftColumnPairs: [
          MapEntry('شروط الدفع', (po['paymentTerms'] ?? 'آجل').toString()),
          MapEntry('الحالة', (po['status'] ?? '-').toString()),
          MapEntry('تاريخ الطلب', (po['date'] ?? '-').toString()),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'أصناف أمر الشراء والتسعير المعتمد',
            headers: const ['#', 'الصنف', 'المورد', 'الكمية', 'سعر الوحدة', 'الإجمالي'],
            rows: items.asMap().entries.map((e) {
              final it = e.value;
              final qty = SafeCast.toInt(it['requestedQty']);
              final cost = SafeCast.toDouble(it['purchaseCost']);
              return [
                '${e.key + 1}',
                (it['name'] ?? '').toString(),
                (it['supplier'] ?? 'غير محدد').toString(),
                '$qty',
                '${cost.toStringAsFixed(2)} ر.س',
                '${(qty * cost).toStringAsFixed(2)} ر.س',
              ];
            }).toList(),
          ),
        ],
        summaryRows: [
          MapEntry('الصافي قبل الضريبة', '${subtotal.toStringAsFixed(2)} ر.س'),
          MapEntry('ضريبة المدخلات (${(taxRate * 100).toStringAsFixed(0)}%)', '${vat.toStringAsFixed(2)} ر.س'),
          MapEntry('إجمالي أمر الشراء', '${grand.toStringAsFixed(2)} ر.س'),
        ],
        notes: (po['notes'] ?? '').toString(),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير أمر الشراء بنجاح: $path'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير أمر الشراء: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showRejectReasonDialog(BuildContext context, Map<String, dynamic> po) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [reasonCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('الرفض المالي للطلب - ${po['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
          content: TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'سبب الرفض المالي *',
              hintText: 'مثال: عدم توفر السيولة أو تجاوز الميزانية المخصصة',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('تراجع')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () {
                final reason = reasonCtrl.text.trim();
                if (reason.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال سبب الرفض المالي'), backgroundColor: Colors.red),
                  );
                  return;
                }
                context.read<VeterinaryProvider>().rejectPurchaseRequisition(
                      po['id'],
                      rejectedBy: 'محاسب المشتريات',
                      reason: reason,
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم رفض الطلب ${po['id']} مالياً'), backgroundColor: Colors.red),
                );
              },
              child: const Text('تأكيد الرفض'),
            ),
          ],
        ),
      )),
    );
  }

  void _showIssuePoDialog(BuildContext context, Map<String, dynamic> po) {
    final items = (po['items'] as List?) ?? [];
    final subtotal = _calculatePoSubtotal(po);
    bool applyVat = _poTaxRate(po) > 0;
    String paymentTerms = 'آجل (ذمم دائنة - 30 يوم)';

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          final vatRate = applyVat ? 0.15 : 0.0;
          final vat = SafeCast.roundMoney(subtotal * vatRate);
          final grandTotal = SafeCast.roundMoney(subtotal + vat);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'مراجعة وإصدار أمر الشراء (PO) - ${po['id']}',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
              ),
              content: SizedBox(
                width: 520,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الموردون: ${_extractSuppliersLabel(po)}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('معتمد من: ${po['managerApprovedBy'] ?? 'المدير العام'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                      const SizedBox(height: 12),
                      ...items.map((item) {
                        final qty = SafeCast.toInt(item['requestedQty']);
                        final cost = SafeCast.toDouble(item['purchaseCost']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${item['name']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold)),
                                    Text('المورد: ${item['supplier'] ?? 'غير محدد'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              Text('$qty × ${cost.toStringAsFixed(2)} = ${(qty * cost).toStringAsFixed(2)} ر.س',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF800020))),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: paymentTerms,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'شروط الدفع المحاسبية', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'آجل (ذمم دائنة - 30 يوم)', child: Text('آجل (ذمم دائنة - 30 يوم)')),
                          DropdownMenuItem(value: 'تحويل بنكي عند الاستلام', child: Text('تحويل بنكي عند الاستلام')),
                          DropdownMenuItem(value: 'دفع نقدي من الخزينة', child: Text('دفع نقدي من الخزينة')),
                        ],
                        onChanged: (v) {
                          if (v != null) setDlgState(() => paymentTerms = v);
                        },
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: applyVat,
                        onChanged: (v) => setDlgState(() => applyVat = v ?? true),
                        title: const Text('خاضع لضريبة القيمة المضافة (15%)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('الصافي قبل الضريبة:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                Text('${subtotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('ضريبة المدخلات (${applyVat ? '15%' : '0%'}):', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                Text('${vat.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                              ],
                            ),
                            const Divider(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('الإجمالي المعتمد لأمر الشراء:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                                Text('${grandTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F6224))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showRejectReasonDialog(context, po);
                  },
                  child: const Text('رفض مالي', style: TextStyle(color: Colors.red)),
                ),
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                  onPressed: () {
                    if (items.isEmpty || _extractSuppliersLabel(po) == 'غير محدد') {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('يجب تحديد الموردين والأصناف قبل إصدار أمر الشراء'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    po['taxRate'] = vatRate;
                    context.read<VeterinaryProvider>().issuePurchaseOrderAccountant(
                          po['id'],
                          issuedBy: 'محاسب المشتريات',
                          paymentTerms: paymentTerms,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم إصدار أمر الشراء (PO) للطلب ${po['id']} وتوجيهه لاستلام الشحنات بالمخزن الرئيسي'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  icon: const Icon(Icons.verified_outlined, size: 16),
                  label: const Text('اعتماد وإصدار أمر الشراء (PO)'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPoCard(Map<String, dynamic> po) {
    final String supplier = _extractSuppliersLabel(po);
    final String status = (po['status'] ?? '').toString();
    final double total = _calculatePoSubtotal(po) * (1 + _poTaxRate(po));
    final List<dynamic> items = (po['items'] as List?) ?? [];
    final Color statusColor = _statusColor(status);
    final bool canIssuePo = status == 'تم الاعتماد - تحويل للمحاسب';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${po['id']} | المورد: $supplier',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      const SizedBox(height: 4),
                      Text('${items.length} صنف - الإجمالي شامل الضريبة: ${total.toStringAsFixed(2)} ر.س',
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: statusColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Column(
              children: items.take(3).map((item) {
                final qty = (item['requestedQty'] as num?)?.toInt() ?? 0;
                final cost = (item['purchaseCost'] as num?)?.toDouble() ?? 0.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(item['name'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                      Text('$qty × ${cost.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF800020))),
                    ],
                  ),
                );
              }).toList(),
            ),
            if (items.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('+ ${items.length - 3} أصناف أخرى', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (status == 'تم إصدار أمر الشراء (PO)' || status == 'تم استلام الشحنة وتدريجها')
                  OutlinedButton.icon(
                    onPressed: () => _exportPoPdf(context, po),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text('طباعة أمر الشراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                if (canIssuePo) ...[
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showIssuePoDialog(context, po),
                    icon: const Icon(Icons.verified_outlined, size: 16),
                    label: const Text('مراجعة وإصدار أمر الشراء (PO)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoTableRow(Map<String, dynamic> po, {bool isHeader = false}) {
    final String supplier = isHeader ? 'المورد / رقم الطلب' : '${po['id']} - ${_extractSuppliersLabel(po)}';
    final String status = (po['status'] ?? '').toString();
    final double total = isHeader ? 0.0 : _calculatePoSubtotal(po) * (1 + _poTaxRate(po));
    final List<dynamic> items = (po['items'] as List?) ?? [];
    final Color statusColor = _statusColor(status);
    final bool canIssuePo = !isHeader && status == 'تم الاعتماد - تحويل للمحاسب';

    final textStyle = isHeader
        ? const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)
        : const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isHeader ? Colors.grey.shade100 : Colors.transparent,
        border: Border(top: BorderSide(color: isHeader ? Colors.transparent : Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(supplier, style: textStyle.copyWith(fontFamily: 'TajawalM'))),
          Expanded(flex: 1, child: Text(isHeader ? 'الأصناف' : '${items.length} صنف', textAlign: TextAlign.center, style: textStyle)),
          Expanded(
            flex: 2,
            child: Text(
              isHeader ? 'الإجمالي (شامل الضريبة)' : '${total.toStringAsFixed(2)} ر.س',
              textAlign: TextAlign.center,
              style: textStyle.copyWith(color: isHeader ? AppColors.textDark : const Color(0xFF800020), fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.center,
              child: isHeader
                  ? Text('الحالة', textAlign: TextAlign.center, style: textStyle)
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(status, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: statusColor)),
                    ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.center,
              child: isHeader
                  ? Text('إجراء', textAlign: TextAlign.center, style: textStyle)
                  : (canIssuePo
                      ? ElevatedButton.icon(
                          onPressed: () => _showIssuePoDialog(context, po),
                          icon: const Icon(Icons.verified_outlined, size: 15),
                          label: const Text('إصدار PO', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(po['poNumber']?.toString() ?? '-', style: textStyle.copyWith(color: AppColors.textGray)),
                            if (status == 'تم إصدار أمر الشراء (PO)' || status == 'تم استلام الشحنة وتدريجها')
                              IconButton(
                                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16, color: Color(0xFF800020)),
                                tooltip: 'طباعة أمر الشراء',
                                onPressed: () => _exportPoPdf(context, po),
                              ),
                          ],
                        )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: color)),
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
    final allPOs = provider.purchaseRequisitionsList.where((req) =>
        req['status'] == 'تم الاعتماد - تحويل للمحاسب' ||
        req['status'] == 'تم إصدار أمر الشراء (PO)' ||
        req['status'] == 'تم استلام الشحنة وتدريجها' ||
        req['status'] == 'مرفوض').toList();

    final query = _searchCtrl.text.trim().toLowerCase();
    final List<Map<String, dynamic>> filteredPOs = allPOs.where((po) {
      if (_selectedFilter != 'الكل' && po['status'] != _selectedFilter) return false;
      if (query.isEmpty) return true;
      final id = (po['id'] ?? '').toString().toLowerCase();
      final poNo = (po['poNumber'] ?? '').toString().toLowerCase();
      final sups = _extractSuppliersLabel(po).toLowerCase();
      final itemMatch = ((po['items'] as List?) ?? const []).any((it) => (it['name'] ?? '').toString().toLowerCase().contains(query));
      return id.contains(query) || poNo.contains(query) || sups.contains(query) || itemMatch;
    }).toList();

    final awaitingCount = filteredPOs.where((po) => po['status'] == 'تم الاعتماد - تحويل للمحاسب').length;
    final issuedCount = filteredPOs.where((po) => po['status'] == 'تم إصدار أمر الشراء (PO)' || po['status'] == 'تم استلام الشحنة وتدريجها').length;
    final totalValue = filteredPOs
        .where((po) => po['status'] != 'مرفوض')
        .fold<double>(0.0, (sum, po) => sum + (_calculatePoSubtotal(po) * (1 + _poTaxRate(po))));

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
                Container(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 14),
                  color: Colors.white,
                  child: Row(
                    children: [
                      IconButton(icon: const Icon(Icons.arrow_forward), onPressed: widget.onBack),
                      const SizedBox(width: 8),
                      const ErpBreadcrumb(items: ['المشتريات', 'أوامر الشراء (محاسب)']),
                      const Spacer(),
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
                        Text(
                          'أوامر الشراء المحولة من الإدارة العامة (محاسب المشتريات)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: const Color(0xFF800020)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'مراجعة طلبات الشراء المعتمدة من المدير العام، وإصدار أوامر الشراء الرسمية (PO) لتحويلها للاستلام بالمخزن الرئيسي',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 13 : 12, color: AppColors.textGray),
                        ),
                        const SizedBox(height: 20),
                        if (isDesktop)
                          Row(
                            children: [
                              Expanded(child: _buildKpiCard('بانتظار إصدار PO', '$awaitingCount', Icons.hourglass_empty, Colors.orange)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('أوامر شراء صادرة', '$issuedCount', Icons.check_circle_outline, Colors.green)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('إجمالي القيمة (شامل الضريبة)', '${totalValue.toStringAsFixed(0)} ر.س', Icons.attach_money, Colors.blue)),
                            ],
                          )
                        else
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildKpiCard('بانتظار إصدار PO', '$awaitingCount', Icons.hourglass_empty, Colors.orange),
                              _buildKpiCard('أوامر شراء صادرة', '$issuedCount', Icons.check_circle_outline, Colors.green),
                              _buildKpiCard('إجمالي القيمة', '${totalValue.toStringAsFixed(0)} ر.س', Icons.attach_money, Colors.blue),
                            ],
                          ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'بحث برقم الطلب أو رقم أمر الشراء (PO) أو المورد أو الصنف...',
                            hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5),
                            prefixIcon: const Icon(Icons.search, size: 18),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _filters.map((f) {
                            final selected = _selectedFilter == f;
                            return FilterChip(
                              label: Text(
                                f,
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: isDesktop ? 13 : 12,
                                  color: selected ? Colors.white : AppColors.textDark,
                                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              selected: selected,
                              onSelected: (v) => setState(() => _selectedFilter = f),
                              backgroundColor: Colors.white,
                              selectedColor: const Color(0xFF800020),
                              checkmarkColor: Colors.white,
                              side: BorderSide(color: selected ? const Color(0xFF800020) : Colors.grey.shade300),
                              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: 8),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        if (filteredPOs.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                            child: const Center(
                              child: Column(
                                children: [
                                  Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey),
                                  SizedBox(height: 12),
                                  Text('لا توجد أوامر شراء مطابقة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                                  SizedBox(height: 4),
                                  Text('ستظهر هنا الطلبات المعتمدة من المدير العام لإصدار أمر الشراء', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                                ],
                              ),
                            ),
                          )
                        else if (isDesktop)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              children: [
                                _buildPoTableRow(const {}, isHeader: true),
                                ...filteredPOs.map((po) => _buildPoTableRow(po)),
                              ],
                            ),
                          )
                        else
                          ...filteredPOs.map((po) => _buildPoCard(po)),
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
