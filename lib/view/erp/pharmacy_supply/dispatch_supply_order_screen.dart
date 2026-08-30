import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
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
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.orderData['status'] ?? 'معلق';
  }

  void _dispatchOrder() {
    final orderId = widget.orderData['id'];
    context.read<VeterinaryProvider>().dispatchSupplyOrder(orderId);
    setState(() {
      _status = 'تم الصرف';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم صرف الطلبية وتوجيهها للشحن للصيدلية الفرعية بنجاح'),
        backgroundColor: Color(0xFF0F6224),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = (widget.orderData['items'] as List?) ?? [];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Navigation Bar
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
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'طلبات الإمداد', 'تفاصيل وصرف الطلبية']),
                  const Spacer(),
                  if (_status == 'معلق')
                    ElevatedButton.icon(
                      onPressed: _dispatchOrder,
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
                        children: [
                          const Icon(Icons.check_circle, color: Color(0xFF0F6224), size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'حالة الطلبية: $_status',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF0F6224), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'رقم الطلب : ${widget.orderData['id']}',
                                style: const TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF800020),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'تاريخ الطلب : ${widget.orderData['date']}',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${widget.orderData['branchName']}',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.orderData['branchLocation']} | ${widget.orderData['branchPhone']}',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      const Text(
                        'الأدوية والكميات المطلوبة للصرف:',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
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
                              children: const [
                                Padding(padding: EdgeInsets.all(12), child: Text('#', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('اسم الدواء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('الكمية المطلوبة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('رقم الدفعة (Batch)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('تاريخ الصلاحية المصروفة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                              ],
                            ),
                            ...List.generate(items.length, (idx) {
                              final item = items[idx];
                              return TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.all(14), child: Text('${idx + 1}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR'))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text(item['name'] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text('${item['qty']} ${item['unit'] ?? ''}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', color: Color(0xFF0F6224), fontWeight: FontWeight.bold))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text(item['batchNo'] ?? '1291', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR'))),
                                  const Padding(padding: EdgeInsets.all(14), child: Text('19/7/2026', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalR', color: Color(0xFF800020)))),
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
