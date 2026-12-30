import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class ManagerPurchaseApprovalScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ManagerPurchaseApprovalScreen({super.key, required this.onBack});

  @override
  State<ManagerPurchaseApprovalScreen> createState() => _ManagerPurchaseApprovalScreenState();
}

class _ManagerPurchaseApprovalScreenState extends State<ManagerPurchaseApprovalScreen> {
  Color _statusColor(String status) {
    if (status == 'بانتظار موافقة المدير') return Colors.amber.shade800;
    if (status == 'مرفوض') return Colors.red;
    if (status == 'تم استلام الشحنة وتدريجها' || status == 'تم إصدار أمر الشراء (PO)' || status.contains('معتمد') || status.contains('الاعتماد')) {
      return const Color(0xFF0F6224);
    }
    return Colors.blueGrey;
  }

  void _showRejectDialog(BuildContext context, Map<String, dynamic> reqData) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [reasonCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('رفض طلب الشراء - ${reqData['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
          content: TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'سبب الرفض',
              hintText: 'مثال: الكمية غير مبررة أو الميزانية غير متاحة حالياً',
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
                    const SnackBar(content: Text('يرجى كتابة سبب الرفض'), backgroundColor: Colors.red),
                  );
                  return;
                }
                context.read<VeterinaryProvider>().rejectPurchaseRequisition(
                      reqData['id'],
                      rejectedBy: 'المدير العام',
                      reason: reason,
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم رفض طلب الشراء ${reqData['id']}'), backgroundColor: Colors.red),
                );
              },
              child: const Text('تأكيد الرفض'),
            ),
          ],
        ),
      )),
    );
  }

  void _showDetailsDialog(BuildContext context, Map<String, dynamic> reqData) {
    final items = (reqData['items'] as List?) ?? [];
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('تفاصيل طلب الشراء - ${reqData['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold)),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الحالة: ${reqData['status'] ?? '-'}', style: TextStyle(fontFamily: 'TajawalM', color: _statusColor((reqData['status'] ?? '').toString()))),
                  Text('التاريخ: ${reqData['date'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  if ((reqData['notes'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('الملاحظات: ${reqData['notes']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                  ],
                  if ((reqData['rejectionReason'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('سبب الرفض: ${reqData['rejectionReason']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
                  ],
                  const Divider(height: 18),
                  ...items.map((it) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• ${it['name']} — كمية: ${it['requestedQty']} | المورد: ${it['supplier'] ?? 'غير محدد'} | التكلفة: ${it['purchaseCost'] ?? '-'}',
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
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

  void _showApprovalDialog(BuildContext context, Map<String, dynamic> reqData, {required bool isDesktop, required bool isTablet}) {
    final provider = context.read<VeterinaryProvider>();
    final suppliers = provider.activeSuppliersList.isNotEmpty ? provider.activeSuppliersList : provider.suppliersList;
    final items = (reqData['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

    for (final it in items) {
      it['supplier'] ??= suppliers.isNotEmpty ? (suppliers.first['name'] ?? '') : '';
      it['purchaseCost'] ??= provider.getProductCostPrice(it['name'].toString(), sku: it['sku']?.toString(), fallback: 0.0);
      it['sellingPrice'] ??= provider.getProductSellingPrice(it['name'].toString(), sku: it['sku']?.toString(), fallback: 0.0);
    }
    final costCtrls = items.map((it) => TextEditingController(text: SafeCast.toDouble(it['purchaseCost']).toStringAsFixed(2))).toList();
    final sellCtrls = items.map((it) => TextEditingController(text: SafeCast.toDouble(it['sellingPrice']).toStringAsFixed(2))).toList();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [...costCtrls, ...sellCtrls],
        child: StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(maxWidth: isDesktop ? 700 : (isTablet ? 600 : 480)),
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
                              'اعتماد طلب الشراء وتحديد المورد والأسعار - ${reqData['id']}',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 18 : 16, fontWeight: FontWeight.bold, color: const Color(0xFF800020)),
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('قم بتحديد المورد وسعر الشراء وسعر البيع لكل دواء:', style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 13 : 12, color: AppColors.textGray)),
                      const SizedBox(height: 16),

                    ...List.generate(items.length, (idx) {
                      final item = items[idx];
                      String currentSupplier = item['supplier'] ?? (suppliers.isNotEmpty ? suppliers.first['name'] ?? '' : 'غير محدد');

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
                              'الدواء: ${item['name']} (الكمية المطلوب شراؤها: ${item['requestedQty']} عبوة)',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 13, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: isDesktop ? 220 : double.infinity,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: suppliers.any((s) => s['name'] == currentSupplier) ? currentSupplier : null,
                                    decoration: const InputDecoration(labelText: 'تحديد المورد', border: OutlineInputBorder()),
                                    isExpanded: true,
                                    validator: (v) => (v == null || v.trim().isEmpty) ? 'المورد مطلوب' : null,
                                    items: suppliers.map((s) {
                                      return DropdownMenuItem<String>(
                                        value: s['name'],
                                        child: Text(s['name'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis),
                                      );
                                    }).toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setS(() {
                                          items[idx]['supplier'] = v;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: isDesktop ? 150 : double.infinity,
                                  child: TextFormField(
                                    controller: costCtrls[idx],
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: const InputDecoration(labelText: 'تكلفة الشراء (ر.س)', border: OutlineInputBorder()),
                                    validator: (v) {
                                      final d = double.tryParse(v?.trim() ?? '');
                                      return (d == null || d <= 0) ? 'أدخل تكلفة موجبة' : null;
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: isDesktop ? 150 : double.infinity,
                                  child: TextFormField(
                                    controller: sellCtrls[idx],
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: const InputDecoration(labelText: 'سعر البيع (ر.س)', border: OutlineInputBorder()),
                                    validator: (v) {
                                      final sell = double.tryParse(v?.trim() ?? '');
                                      final cost = double.tryParse(costCtrls[idx].text.trim()) ?? 0.0;
                                      if (sell == null || sell <= 0) return 'أدخل سعراً موجباً';
                                      if (sell < cost) return 'أقل من التكلفة!';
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

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            for (int i = 0; i < items.length; i++) {
                              items[i]['purchaseCost'] = SafeCast.toDouble(costCtrls[i].text.trim());
                              items[i]['sellingPrice'] = SafeCast.toDouble(sellCtrls[i].text.trim());
                            }
                            provider.approvePurchaseRequisitionByManager(reqData['id'], items);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم اعتماد طلب الشراء وتحديد المورد وتوجيهه للمحاسب إصدار أمر الشراء'),
                                backgroundColor: Color(0xFF0F6224),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle, size: 16),
                          label: const Text('اعتماد وتحويل للمحاسب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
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

  Widget _buildRequestCard(Map<String, dynamic> req, {required bool isDesktop, required bool isTablet}) {
    final status = (req['status'] ?? '').toString();
    final isPending = status == 'بانتظار موافقة المدير';
    final statusColor = _statusColor(status);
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
                child: Text('طلب رقم: ${req['id']} | التاريخ: ${req['date']}', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 13, fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 10, vertical: isDesktop ? 4 : 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  status,
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 12 : 11, color: statusColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('ملاحظات المخزن: ${req['notes'] ?? 'لا يوجد'}', style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 12 : 11, color: AppColors.textGray)),
          const SizedBox(height: 12),

          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: items.map((it) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 10, vertical: isDesktop ? 6 : 5),
                decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(6)),
                child: Text('${it['name']} (مطلوب: ${it['requestedQty']}) - المورد: ${it['supplier'] ?? 'لم يحدد'}', style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 12 : 11)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          if (isPending)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showRejectDialog(context, req),
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('رفض الطلب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 14 : 12, vertical: isDesktop ? 10 : 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _showApprovalDialog(context, req, isDesktop: isDesktop, isTablet: isTablet),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: const Text('تحديد المورد والأسعار والاعتماد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF800020),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 14, vertical: isDesktop ? 10 : 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildRequestTableRow(Map<String, dynamic> req, {required bool isHeader, required bool isDesktop}) {
    final status = (req['status'] ?? '').toString();
    final isPending = status == 'بانتظار موافقة المدير';
    final statusColor = _statusColor(status);
    final items = (req['items'] as List?) ?? [];
    final itemSummary = items.isEmpty
        ? '0 صنف'
        : '${items.length} صنف (${items.take(2).map((e) => e['name']).join('، ')})';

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
          Expanded(flex: 3, child: Text(isHeader ? 'رقم الطلب / التاريخ' : '${req['id']} | ${req['date']}', style: textStyle.copyWith(fontFamily: 'TajawalM'))),
          Expanded(flex: 2, child: Text(isHeader ? 'الأصناف' : itemSummary, textAlign: TextAlign.center, style: textStyle, overflow: TextOverflow.ellipsis)),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.center,
              child: isHeader
                  ? Text('الحالة', textAlign: TextAlign.center, style: textStyle)
                  : Container(
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 10 : 8, vertical: isDesktop ? 4 : 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 11 : 10, fontWeight: FontWeight.bold, color: statusColor),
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
                  : (isPending
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_note, size: 18, color: Color(0xFF800020)),
                              onPressed: () => _showApprovalDialog(context, req, isDesktop: isDesktop, isTablet: false),
                              tooltip: 'اعتماد وتحديد المورد والأسعار',
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                              onPressed: () => _showRejectDialog(context, req),
                              tooltip: 'رفض الطلب',
                            ),
                          ],
                        )
                      : IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                          onPressed: () => _showDetailsDialog(context, req),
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

    final pendingCount = list.where((req) => req['status'] == 'بانتظار موافقة المدير').length;
    final approvedCount = list.where((req) =>
        req['status'] == 'تم الاعتماد - تحويل للمحاسب' ||
        req['status'] == 'تم إصدار أمر الشراء (PO)' ||
        req['status'] == 'تم استلام الشحنة وتدريجها').length;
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
                      ErpBreadcrumb(items: ['الإدارة العامة', 'موافقات الشراء والأسعار']),
                      const Spacer(),
                      if (isDesktop) ...[
                        Container(width: 1, height: 30, color: Colors.grey.shade300, margin: const EdgeInsets.symmetric(horizontal: 12)),
                        ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              final path = await LabExportService.exportOfficialDocumentHtml(
                                filePrefix: 'manager_purchase_approvals',
                                docTitle: 'تقرير موافقات الشراء والأسعار',
                                bannerTitle: 'تقرير موافقات طلبات الشراء - Purchase Approvals',
                                docNumber: 'MPA-${DateTime.now().year}',
                                rightColumnPairs: [
                                  MapEntry('إجمالي الطلبات', '${list.length}'),
                                  MapEntry('بانتظار الموافقة', '$pendingCount'),
                                ],
                                leftColumnPairs: [
                                  MapEntry('الطلبات المعتمدة', '$approvedCount'),
                                  MapEntry('إجمالي الأصناف', '$totalItems'),
                                ],
                                sections: [
                                  OfficialDocumentSection(
                                    title: 'سجل طلبات الشراء واعتمادات الإدارة',
                                    headers: const ['رقم الطلب', 'التاريخ', 'عدد الأصناف', 'الملاحظات', 'الحالة'],
                                    rows: list.map((r) => [
                                          (r['id'] ?? '').toString(),
                                          (r['date'] ?? '').toString(),
                                          '${(r['items'] as List?)?.length ?? 0}',
                                          (r['notes'] ?? '-').toString(),
                                          (r['status'] ?? '').toString(),
                                        ]).toList(),
                                    highlightLastColumnStatus: true,
                                  ),
                                ],
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('تم تصدير تقرير الموافقات بنجاح: $path'), backgroundColor: Colors.green),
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
                          'طلبات شراء الأدوية الواردة من المخزن الرئيسي (موافقات المدير العام)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: const Color(0xFF800020)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'مراجعة طلبات الشراء، تحديد الموردين وأسعار الشراء/البيع، والاعتماد لتحويلها للمحاسبة لإصدار أوامر الشراء',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 13 : 12, color: AppColors.textGray),
                        ),
                        const SizedBox(height: 20),

                        // KPI Cards
                        if (isDesktop) ...[
                          Row(
                            children: [
                              Expanded(child: _buildKpiCard('بانتظار الموافقة', '$pendingCount', Icons.pending_actions, Colors.amber.shade700, isDesktop: isDesktop)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('معتمد للمحاسب', '$approvedCount', Icons.check_circle_outline, Colors.green, isDesktop: isDesktop)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('إجمالي الأصناف', '$totalItems', Icons.format_list_numbered, Colors.blue, isDesktop: isDesktop)),
                            ],
                          ),
                        ] else ...[
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildKpiCard('بانتظار الموافقة', '$pendingCount', Icons.pending_actions, Colors.amber.shade700, isDesktop: isDesktop),
                              _buildKpiCard('معتمد للمحاسب', '$approvedCount', Icons.check_circle_outline, Colors.green, isDesktop: isDesktop),
                              _buildKpiCard('إجمالي الأصناف', '$totalItems', Icons.format_list_numbered, Colors.blue, isDesktop: isDesktop),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),

                        // Requests List/Table - Responsive
                        if (list.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey.shade400),
                                  const SizedBox(height: 12),
                                  Text('لا توجد طلبات شراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                                  const SizedBox(height: 4),
                                  Text('ستظهر هنا طلبات الشراء الواردة من المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                                ],
                              ),
                            ),
                          )
                        else if (isDesktop) ...[
                          // Desktop: DataTable style with horizontal scroll
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: IntrinsicWidth(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minWidth: 750),
                                  child: Column(
                                    children: [
                                      _buildRequestTableRow({'id': '', 'date': '', 'status': '', 'items': []}, isHeader: true, isDesktop: true),
                                      ...list.map((req) => _buildRequestTableRow(req, isHeader: false, isDesktop: true)).toList(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Mobile/Tablet: Card list
                          ...list.map((req) => _buildRequestCard(req, isDesktop: isDesktop, isTablet: isTablet)).toList(),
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