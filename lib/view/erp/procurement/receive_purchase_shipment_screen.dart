import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ReceivePurchaseShipmentScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ReceivePurchaseShipmentScreen({super.key, required this.onBack});

  @override
  State<ReceivePurchaseShipmentScreen> createState() => _ReceivePurchaseShipmentScreenState();
}

class _ReceivePurchaseShipmentScreenState extends State<ReceivePurchaseShipmentScreen> {
  void _showReceiveDialog(Map<String, dynamic> reqData) {
    final provider = context.read<VeterinaryProvider>();
    final items = List<Map<String, dynamic>>.from(reqData['items'] as List);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 650),
              width: MediaQuery.of(context).size.width * 0.9,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'استلام الشحنة وتدريج الصلاحيات بالمخزن الرئيسي - ${reqData['id']}',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('قم بإدخال أرقام الدفعات (Batch Numbers) وتواريخ الصلاحية للأدوية المستلمة:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                    const SizedBox(height: 16),

                    ...List.generate(items.length, (idx) {
                      final item = items[idx];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الدواء: ${item['name']} (الكمية المستلمة: ${item['requestedQty']} عبوة) - المورد: ${item['supplier']}',
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    initialValue: item['batchNo'] != null && item['batchNo'].toString().isNotEmpty ? item['batchNo'] : 'BATCH-2026-12',
                                    decoration: const InputDecoration(labelText: 'رقم الدفعة / التشغيلة (Batch No)', border: OutlineInputBorder()),
                                    onChanged: (v) {
                                      items[idx]['batchNo'] = v;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: item['expiryDate'] != null && item['expiryDate'].toString().isNotEmpty ? item['expiryDate'] : '19/7/2028',
                                    decoration: const InputDecoration(labelText: 'تاريخ انتهاء الصلاحية', border: OutlineInputBorder()),
                                    onChanged: (v) {
                                      items[idx]['expiryDate'] = v;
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
                            provider.receiveAndStockPurchaseShipment(reqData['id'], items);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم استلام الشحنة وتدريج الأدوية بتواريخ الصلاحيات والدفعات في المخزن الرئيسي بنجاح'),
                                backgroundColor: Color(0xFF0F6224),
                              ),
                            );
                          },
                          icon: const Icon(Icons.inventory_2_outlined, size: 16),
                          label: const Text('تأكيد الاستلام وتدريج المخزن', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
    );
  }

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
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'استلام الشحنات وتدريج الصلاحيات']),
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
                      'أوامر الشراء المستلمة من الموردين والتدرج بالمخزن الرئيسي',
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
                        final isStocked = status == 'تم استلام الشحنة وتدريجها';
                        final isPOCreated = status == 'تم إصدار أمر الشراء (PO)';
                        final items = (req['items'] as List?) ?? [];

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
                                  Text('شحنة طلب رقم: ${req['id']} | التاريخ: ${req['date']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isStocked ? const Color(0xFF0F6224).withValues(alpha: 0.1) : Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: isStocked ? const Color(0xFF0F6224) : Colors.orange),
                                    ),
                                    child: Text(
                                      isStocked ? 'تم إدراج الشحنة بالصلاحيات بالمخزن الرئيسي' : status,
                                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: isStocked ? const Color(0xFF0F6224) : Colors.orange.shade800, fontWeight: FontWeight.bold),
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
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(6)),
                                    child: Text('${it['name']} (الكمية: ${it['requestedQty']}) - Batch: ${it['batchNo'] ?? 'غير محدد'} - Expiry: ${it['expiryDate'] ?? 'غير محدد'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),

                              if (isPOCreated)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _showReceiveDialog(req),
                                    icon: const Icon(Icons.add_task, size: 16),
                                    label: const Text('إدخال تواريخ الصلاحية واستلام بالمخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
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
