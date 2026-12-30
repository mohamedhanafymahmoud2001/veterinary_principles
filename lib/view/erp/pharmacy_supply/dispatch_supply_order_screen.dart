import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class DispatchSupplyOrderScreen extends StatefulWidget {
  final Map<String, dynamic> orderData;
  final VoidCallback onBack;

  const DispatchSupplyOrderScreen({
    super.key,
    required this.orderData,
    required this.onBack,
  });

  @override
  State<DispatchSupplyOrderScreen> createState() => _DispatchSupplyOrderScreenState();
}

class _DispatchSupplyOrderScreenState extends State<DispatchSupplyOrderScreen> {
  Future<void> _dispatchOrder(Map<String, dynamic> order) async {
    final accProv = context.read<AccountingProvider>();
    if (accProv.isPeriodClosed(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الفترة المحاسبية الحالية مغلقة — تعذر صرف الطلبية وترحيل القيد المخزني'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isLabOrder = order['department'] == 'lab' ||
        (order['branchName'] ?? '').toString().contains('مختبر');
    final orderId = order['id'].toString();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('تأكيد صرف الطلبية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
          content: Text(
            'هل تريد تأكيد خصم الكميات من المخزن الرئيسي وشحن الطلبية $orderId إلى ${order['branchName']}؟',
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تأكيد الصرف'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    final vetProv = context.read<VeterinaryProvider>();
    final String? error;
    try {
      error = vetProv.dispatchSupplyOrder(orderId, postTransfer: (cost) {
        accProv.recordWarehouseTransferEntry(
          referenceId: orderId,
          summary: 'صرف طلب إمداد ${isLabOrder ? 'للمختبر' : 'للصيدلية'} (${order['branchName'] ?? ''})',
          totalCost: cost,
          createdBy: 'أمين المخزن الرئيسي',
          targetCostCenterId: isLabOrder ? 'CC-23' : 'CC-22',
          targetCostCenterName: isLabOrder ? 'المختبر البيطري LIS Hub' : 'الصيدلية المركزية',
        );
      });
    } on Exception catch (failure) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(failure.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red,
      ));
      return;
    }
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم خصم الكميات من المخزن الرئيسي وشحن الطلبية ${isLabOrder ? 'للمختبر' : 'للصيدلية'} بنجاح'),
        backgroundColor: const Color(0xFF0F6224),
      ),
    );
  }

  Future<void> _printDispatchVoucher(Map<String, dynamic> order, List items, bool isLabOrder) async {
    final orderId = order['id']?.toString() ?? '-';
    try {
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'dispatch_voucher_$orderId',
        docTitle: 'سند صرف مخزني $orderId',
        bannerTitle: isLabOrder
            ? 'سند صرف مخزني لكواشف ومستهلكات المختبر - Lab Stock Dispatch Voucher'
            : 'سند صرف مخزني لأدوية ومستلزمات الصيدلية - Pharmacy Stock Dispatch Voucher',
        docNumber: orderId,
        rightColumnPairs: [
          MapEntry('الجهة المستلمة', order['branchName']?.toString() ?? '-'),
          MapEntry('العنوان', order['branchLocation']?.toString() ?? '-'),
          MapEntry('الهاتف', order['branchPhone']?.toString() ?? '-'),
        ],
        leftColumnPairs: [
          MapEntry('رقم الطلب', orderId),
          MapEntry('تاريخ الطلب', order['date']?.toString() ?? '-'),
          MapEntry('الحالة', order['status']?.toString() ?? 'معلق'),
        ],
        sections: [
          OfficialDocumentSection(
            title: isLabOrder ? 'الكواشف والمستهلكات المصروفة' : 'الأدوية والمستلزمات المصروفة',
            headers: const ['#', 'الصنف', 'الكمية', 'رقم الدفعة (Batch)', 'تاريخ الصلاحية'],
            rows: List.generate(items.length, (i) {
              final it = items[i] as Map;
              return [
                '${i + 1}',
                it['name']?.toString() ?? '-',
                '${it['qty'] ?? 0} ${it['unit'] ?? ''}'.trim(),
                it['batchNo']?.toString().isNotEmpty == true ? it['batchNo'].toString() : '-',
                it['expiryDate']?.toString().isNotEmpty == true ? it['expiryDate'].toString() : '-',
              ];
            }),
          ),
        ],
        directorLabel: 'أمين المخزن الرئيسي',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير سند الصرف المخزني: $path'), backgroundColor: const Color(0xFF0F6224)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير سند الصرف: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final orderId = widget.orderData['id']?.toString() ?? '';
    final order = vetProv.supplyOrdersList.firstWhere(
      (o) => o['id']?.toString() == orderId,
      orElse: () => widget.orderData,
    );
    final status = order['status']?.toString() ?? 'معلق';
    final isLabOrder = order['department'] == 'lab' ||
        (order['branchName'] ?? '').toString().contains('مختبر');
    final items = (order['items'] as List?) ?? [];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Navigation Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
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
                      const ErpBreadcrumb(items: ['المخزن الرئيسي', 'طلبات الإمداد', 'تفاصيل وصرف الطلبية']),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _printDispatchVoucher(order, items, isLabOrder),
                        icon: const Icon(Icons.print_outlined, size: 17),
                        label: const Text('طباعة سند الصرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF800020),
                          side: const BorderSide(color: Color(0xFF800020)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      if (status == 'معلق')
                        ElevatedButton.icon(
                          onPressed: () => _dispatchOrder(order),
                          icon: const Icon(Icons.local_shipping_outlined, size: 18),
                          label: const Text(
                            'صرف الطلبية وتأكيد الشحن',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F6224).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF0F6224)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle, color: Color(0xFF0F6224), size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'حالة الطلبية: $status',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF0F6224), fontWeight: FontWeight.bold),
                              ),
                            ],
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
                  ),
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Card Header
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'رقم الطلب : ${order['id']}',
                                style: const TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF800020),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'تاريخ الطلب : ${order['date']}',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${order['branchName']}',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order['branchLocation']} | ${order['branchPhone']}',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      Text(
                        isLabOrder ? 'الكواشف والمستهلكات المطلوبة للصرف:' : 'الأدوية والكميات المطلوبة للصرف:',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 14),

                      // Table of items to dispatch
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1),
                            1: FlexColumnWidth(3),
                            2: FlexColumnWidth(2),
                            3: FlexColumnWidth(2),
                            4: FlexColumnWidth(2.5),
                          },
                          border: TableBorder.symmetric(
                            inside: const BorderSide(color: Color(0xFFF0F0F0), width: 1),
                          ),
                          children: [
                            TableRow(
                              decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
                              children: [
                                const Padding(padding: EdgeInsets.all(12), child: Text('#', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: const EdgeInsets.all(12), child: Text(isLabOrder ? 'اسم الصنف / الكاشف' : 'اسم الدواء', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                const Padding(padding: EdgeInsets.all(12), child: Text('الكمية المطلوبة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                const Padding(padding: EdgeInsets.all(12), child: Text('رقم الدفعة (Batch)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                const Padding(padding: EdgeInsets.all(12), child: Text('تاريخ الصلاحية المصروفة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                              ],
                            ),
                            ...List.generate(items.length, (idx) {
                              final item = items[idx];
                              final batchStr = item['batchNo']?.toString().trim() ?? '';
                              final expiryStr = item['expiryDate']?.toString().trim() ?? '';
                              return TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.all(14), child: Text('${idx + 1}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR'))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text(item['name'] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text('${item['qty']} ${item['unit'] ?? ''}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', color: Color(0xFF0F6224), fontWeight: FontWeight.bold))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text(batchStr.isNotEmpty ? batchStr : '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR'))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text(expiryStr.isNotEmpty ? expiryStr : '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', color: Color(0xFF800020)))),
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
