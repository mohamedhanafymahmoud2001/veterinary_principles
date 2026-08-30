import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ReceiveSupplyOrderScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ReceiveSupplyOrderScreen({super.key, required this.onBack});

  @override
  State<ReceiveSupplyOrderScreen> createState() => _ReceiveSupplyOrderScreenState();
}

class _ReceiveSupplyOrderScreenState extends State<ReceiveSupplyOrderScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final orders = provider.supplyOrdersList;

    // Filter dispatched orders
    final dispatchedOrders = orders.where((o) => o['status'] == 'تم الصرف' || o['status'] == 'تم الاستلام بالفرع').toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: widget.onBack,
                  ),
                  const SizedBox(width: 8),
                  const ErpBreadcrumb(items: ['الصيدلية', 'مخزون الصيدلية', 'استلام طلبيات الإمداد']),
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
                      'طلبيات الإمداد المشحونة إلى الصيدلية الفرعية',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF800020),
                      ),
                    ),
                    const SizedBox(height: 16),

                    dispatchedOrders.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(36),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                'لا توجد طلبيات مصروفة حالياً بانتظار الاستلام',
                                style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: dispatchedOrders.length,
                            itemBuilder: (context, idx) {
                              final order = dispatchedOrders[idx];
                              final isReceived = order['status'] == 'تم الاستلام بالفرع';
                              final items = (order['items'] as List?) ?? [];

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
                                        Text(
                                          'طلب توريد رقم : ${order['id']}',
                                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isReceived ? const Color(0xFF0F6224).withValues(alpha: 0.1) : Colors.orange.shade50,
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: isReceived ? const Color(0xFF0F6224) : Colors.orange),
                                          ),
                                          child: Text(
                                            isReceived ? 'تم إدراج الكميات في مخزون الفرع' : 'قيد الشحن للمحل',
                                            style: TextStyle(
                                              fontFamily: 'TajawalM',
                                              fontSize: 12,
                                              color: isReceived ? const Color(0xFF0F6224) : Colors.orange.shade800,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'الأدوية المستلمة (${items.length} صنف):',
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                    ),
                                    const SizedBox(height: 8),

                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: items.map((it) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF4F6F8),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${it['name']} : ${it['qty']} ${it['unit'] ?? ''}',
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 16),

                                    if (!isReceived)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            provider.confirmSupplyOrderReceipt(order['id']);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('تم تأكيد الاستلام وإضافة الكميات لمخزون الصيدلية الفرعية'),
                                                backgroundColor: Color(0xFF0F6224),
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.check_circle_outline, size: 16),
                                          label: const Text('تأكيد الاستلام وإضافة للمخزون', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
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
