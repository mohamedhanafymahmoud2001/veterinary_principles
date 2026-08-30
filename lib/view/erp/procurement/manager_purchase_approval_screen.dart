import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ManagerPurchaseApprovalScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ManagerPurchaseApprovalScreen({super.key, required this.onBack});

  @override
  State<ManagerPurchaseApprovalScreen> createState() => _ManagerPurchaseApprovalScreenState();
}

class _ManagerPurchaseApprovalScreenState extends State<ManagerPurchaseApprovalScreen> {
  void _showApprovalDialog(Map<String, dynamic> reqData) {
    final provider = context.read<VeterinaryProvider>();
    final suppliers = provider.suppliersList;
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
              constraints: const BoxConstraints(maxWidth: 700),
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
                          'اعتماد طلب الشراء وتحديد المورد والأسعار - ${reqData['id']}',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('قم بتحديد المورد وسعر الشراء وسعر البيع لكل دواء:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                    const SizedBox(height: 16),

                    ...List.generate(items.length, (idx) {
                      final item = items[idx];
                      String currentSupplier = item['supplier'] ?? (suppliers.isNotEmpty ? suppliers.first['name'] ?? '' : 'غير محدد');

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
                              'الدواء: ${item['name']} (الكمية المطلوب شراؤها: ${item['requestedQty']} عبوة)',
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<String>(
                                    value: suppliers.any((s) => s['name'] == currentSupplier) ? currentSupplier : null,
                                    decoration: const InputDecoration(labelText: 'تحديد المورد', border: OutlineInputBorder()),
                                    items: suppliers.map((s) {
                                      return DropdownMenuItem<String>(
                                        value: s['name'],
                                        child: Text(s['name'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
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
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: '${item['purchaseCost'] ?? 100.0}',
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'تكلفة الشراء (ر.س)', border: OutlineInputBorder()),
                                    onChanged: (v) {
                                      items[idx]['purchaseCost'] = double.tryParse(v) ?? 100.0;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: '${item['sellingPrice'] ?? 120.0}',
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'سعر البيع (ر.س)', border: OutlineInputBorder()),
                                    onChanged: (v) {
                                      items[idx]['sellingPrice'] = double.tryParse(v) ?? 120.0;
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
                  const ErpBreadcrumb(items: ['الإدارة العامة', 'موافقات الشراء والأسعار']),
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
                      'طلبات شراء الأدوية الواردة من المخزن الرئيسي (موافقات المدير العام)',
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
                        final isPending = status == 'بانتظار موافقة المدير';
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
                                  Text('طلب رقم: ${req['id']} | التاريخ: ${req['date']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isPending ? Colors.amber.shade50 : const Color(0xFF0F6224).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: isPending ? Colors.amber.shade800 : const Color(0xFF0F6224)),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: isPending ? Colors.amber.shade900 : const Color(0xFF0F6224), fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('ملاحظات المخزن: ${req['notes'] ?? 'لا يوجد'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                              const SizedBox(height: 12),

                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: items.map((it) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(6)),
                                    child: Text('${it['name']} (مطلوب: ${it['requestedQty']}) - المورد: ${it['supplier'] ?? 'لم يحدد'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),

                              if (isPending)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _showApprovalDialog(req),
                                    icon: const Icon(Icons.edit_note, size: 18),
                                    label: const Text('تحديد المورد والأسعار والاعتماد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF800020),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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
