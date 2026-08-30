import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class AccountantPurchaseOrdersScreen extends StatefulWidget {
  final VoidCallback onBack;

  const AccountantPurchaseOrdersScreen({super.key, required this.onBack});

  @override
  State<AccountantPurchaseOrdersScreen> createState() => _AccountantPurchaseOrdersScreenState();
}

class _AccountantPurchaseOrdersScreenState extends State<AccountantPurchaseOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final list = provider.purchaseRequisitionsList;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.arrow_forward), onPressed: widget.onBack),
                  const SizedBox(width: 8),
                  const ErpBreadcrumb(items: ['المحاسبة والشراء', 'أوامر الشراء والتسوية المالية']),
                  const Spacer(),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'طلبات الشراء المعتمدة من المدير العام (مسؤول الشراء / المحاسب)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                    ),
                    const SizedBox(height: 16),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: list.length,
                      itemBuilder: (context, idx) {
                        final req = list[idx];
                        final status = req['status'] ?? '';
                        final isApproved = status == 'تم الاعتماد - تحويل للمحاسب';
                        final isPOCreated = status == 'تم إصدار أمر الشراء (PO)' || status == 'تم استلام الشحنة وتدريجها';
                        final items = (req['items'] as List?) ?? [];

                        double totalCost = 0.0;
                        for (var it in items) {
                          final qty = (it['requestedQty'] as int?) ?? 0;
                          final cost = (it['purchaseCost'] as double?) ?? 0.0;
                          totalCost += qty * cost;
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('طلب رقم: ${req['id']} | التاريخ: ${req['date']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isApproved ? Colors.blue.shade50 : (isPOCreated ? const Color(0xFF0F6224).withValues(alpha: 0.1) : Colors.grey.shade100),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: isApproved ? Colors.blue : (isPOCreated ? const Color(0xFF0F6224) : Colors.grey)),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: isApproved ? Colors.blue.shade900 : (isPOCreated ? const Color(0xFF0F6224) : AppColors.textGray), fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('إجمالي التكلفة التقديرية للطلبية: $totalCost ريال سعودي', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF800020), fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),

                              // Items Table
                              Container(
                                decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE5E7EB)), borderRadius: BorderRadius.circular(8)),
                                child: Table(
                                  columnWidths: const {
                                    0: FlexColumnWidth(2),
                                    1: FlexColumnWidth(2),
                                    2: FlexColumnWidth(1),
                                    3: FlexColumnWidth(1.5),
                                    4: FlexColumnWidth(1.5),
                                  },
                                  children: [
                                    TableRow(
                                      decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
                                      children: const [
                                        Padding(padding: EdgeInsets.all(8), child: Text('اسم الدواء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                                        Padding(padding: EdgeInsets.all(8), child: Text('المورد المعتمد', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                                        Padding(padding: EdgeInsets.all(8), child: Text('الكمية', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                                        Padding(padding: EdgeInsets.all(8), child: Text('سعر الشراء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                                        Padding(padding: EdgeInsets.all(8), child: Text('الإجمالي', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                                      ],
                                    ),
                                    ...items.map((it) {
                                      final qty = (it['requestedQty'] as int?) ?? 0;
                                      final cost = (it['purchaseCost'] as double?) ?? 0.0;
                                      return TableRow(
                                        children: [
                                          Padding(padding: const EdgeInsets.all(8), child: Text('${it['name']}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                                          Padding(padding: const EdgeInsets.all(8), child: Text('${it['supplier'] ?? 'غير محدد'}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                                          Padding(padding: const EdgeInsets.all(8), child: Text('$qty', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                                          Padding(padding: const EdgeInsets.all(8), child: Text('$cost ر.س', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                                          Padding(padding: const EdgeInsets.all(8), child: Text('${qty * cost} ر.س', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                        ],
                                      );
                                    }),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              if (isApproved)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      provider.issuePurchaseOrderAccountant(req['id']);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('تم إصدار أمر الشراء (PO) وتوجيهه للمورد وللمخزن الرئيسي للاستلام'),
                                          backgroundColor: Color(0xFF0F6224),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.receipt_long, size: 16),
                                    label: const Text('إصدار أمر الشراء الرسمي (PO)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0F6224),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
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
}
