import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ReceiveSupplyOrderScreen extends StatefulWidget {
  final VoidCallback onBack;
  final String initialDepartment;

  const ReceiveSupplyOrderScreen({
    super.key,
    required this.onBack,
    this.initialDepartment = 'الكل',
  });

  @override
  State<ReceiveSupplyOrderScreen> createState() => _ReceiveSupplyOrderScreenState();
}

class _ReceiveSupplyOrderScreenState extends State<ReceiveSupplyOrderScreen> {
  late String _departmentFilter;

  @override
  void initState() {
    super.initState();
    _departmentFilter = widget.initialDepartment;
  }

  Future<void> _confirmReceive(BuildContext context, VeterinaryProvider provider, Map<String, dynamic> order) async {
    final isLab = order['department'] == 'lab';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('تأكيد استلام طلبية الإمداد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
          content: Text(
            'هل تم فحص وتطابق أصناف الطلب رقم ${order['id']} وإدخالها إلى ${isLab ? 'مخزون المختبر' : 'مخزون الصيدلية'}؟',
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تأكيد الاستلام'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;

    String? receivedBy;
    try {
      receivedBy = context.read<AuthProvider>().currentUserName;
    } catch (_) {
      receivedBy = isLab ? 'دكتور المختبر البيطري' : null;
    }

    final orderId = order['id'].toString();
    final Map<String, dynamic>? receipt;
    try {
      receipt = provider.confirmSupplyOrderReceipt(orderId, receivedBy: receivedBy,
        receiveLabItems: (items) => context.read<LabProvider>().receiveLabSupplyOrder(items, orderId: orderId));
    } on Exception catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red,
      ));
      return;
    }
    if (receipt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تأكيد الاستلام — تحقق من حالة الطلبية الحالية'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          receipt['department'] == 'lab'
              ? 'تم استلام الإمداد وإضافة الكواشف والمستهلكات لمخزون المختبر'
              : 'تم تأكيد الاستلام وإضافة الكميات لمخزون الصيدلية الفرعية',
        ),
        backgroundColor: const Color(0xFF0F6224),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final orders = provider.supplyOrdersList;

    // Filter dispatched orders
    final dispatchedOrders = orders.where((o) {
      final matchStatus = o['status'] == 'تم الصرف' || o['status'] == 'تم الاستلام بالفرع';
      if (!matchStatus) return false;
      final isLab = o['department'] == 'lab';
      if (_departmentFilter == 'lab' && !isLab) return false;
      if (_departmentFilter == 'pharmacy' && isLab) return false;
      return true;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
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
                      const ErpBreadcrumb(items: ['الإمداد والمخزون', 'استلام طلبيات الإمداد']),
                    ],
                  ),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _departmentFilter,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                        onChanged: (v) {
                          if (v != null) setState(() => _departmentFilter = v);
                        },
                        items: const [
                          DropdownMenuItem(value: 'الكل', child: Text('كل الأقسام')),
                          DropdownMenuItem(value: 'pharmacy', child: Text('الصيدلية الفرعية')),
                          DropdownMenuItem(value: 'lab', child: Text('المختبر البيطري')),
                        ],
                      ),
                    ),
                  ),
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
                      'طلبيات الإمداد المشحونة إلى الصيدلية والمختبر',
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
                                        Expanded(
                                          child: Text(
                                            'طلب توريد رقم : ${order['id']} (${order['department'] == 'lab' ? 'المختبر البيطري' : 'الصيدلية الفرعية'})',
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          flex: 0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isReceived ? const Color(0xFF0F6224).withValues(alpha: 0.1) : Colors.orange.shade50,
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(color: isReceived ? const Color(0xFF0F6224) : Colors.orange),
                                            ),
                                            child: Text(
                                              isReceived ? 'تم إدراج الكميات في مخزون القسم' : 'قيد الشحن للقسم',
                                              style: TextStyle(
                                                fontFamily: 'TajawalM',
                                                fontSize: 12,
                                                color: isReceived ? const Color(0xFF0F6224) : Colors.orange.shade800,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'الأصناف المشحونة (${items.length} صنف):',
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                    ),
                                    const SizedBox(height: 8),

                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: items.map((it) {
                                        final batch = it['batchNo']?.toString().trim() ?? '';
                                        final exp = it['expiryDate']?.toString().trim() ?? '';
                                        final meta = [
                                          if (batch.isNotEmpty) 'تشغيلة: $batch',
                                          if (exp.isNotEmpty) 'انتهاء: $exp',
                                        ].join(' | ');
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF4F6F8),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${it['name']} : ${it['qty']} ${it['unit'] ?? ''}${meta.isNotEmpty ? ' ($meta)' : ''}',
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
                                          onPressed: () => _confirmReceive(context, provider, order),
                                          icon: const Icon(Icons.check_circle_outline, size: 16),
                                          label: Text(
                                            order['department'] == 'lab'
                                                ? 'تأكيد استلام دكتور المختبر وإضافة للمخزون'
                                                : 'تأكيد الاستلام وإضافة للمخزون',
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF0F6224),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                        ),
                                      )
                                    else if ((order['receivedBy'] ?? '').toString().trim().isNotEmpty)
                                      Text(
                                        'تم تأكيد الاستلام بواسطة: ${order['receivedBy']}',
                                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF0F6224)),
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
