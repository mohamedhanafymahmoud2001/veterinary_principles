import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class CreatePurchaseRequisitionScreen extends StatefulWidget {
  final VoidCallback onBack;

  const CreatePurchaseRequisitionScreen({super.key, required this.onBack});

  @override
  State<CreatePurchaseRequisitionScreen> createState() => _CreatePurchaseRequisitionScreenState();
}

class _CreatePurchaseRequisitionScreenState extends State<CreatePurchaseRequisitionScreen> {
  final TextEditingController _notesCtrl = TextEditingController();
  final List<Map<String, dynamic>> _items = [
    {'name': 'بانادول 500 ملغ', 'requestedQty': 500},
    {'name': 'أموكسيسيلين 250 ملغ', 'requestedQty': 300},
  ];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _addItem() {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '100');

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إضافة دواء لطلب الشراء',
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الدواء / العلاج المطلوب',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'الكمية المطلوبة للمخزن الرئيسي',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800020), foregroundColor: Colors.white),
                      onPressed: () {
                        if (nameCtrl.text.trim().isNotEmpty) {
                          setState(() {
                            _items.add({
                              'name': nameCtrl.text.trim(),
                              'requestedQty': int.tryParse(qtyCtrl.text.trim()) ?? 100,
                            });
                          });
                        }
                        Navigator.pop(ctx);
                      },
                      child: const Text('إضافة'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitRequisition() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إضافة دواء واحد على الأقل')),
      );
      return;
    }

    final provider = context.read<VeterinaryProvider>();
    provider.addPurchaseRequisition(_notesCtrl.text.trim(), _items);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم رفع طلب الشراء بنجاح للمدير العام والمحاسب'),
        backgroundColor: Color(0xFF0F6224),
      ),
    );
    widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Bar Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.arrow_forward), onPressed: widget.onBack),
                  const SizedBox(width: 8),
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'طلبات الشراء', 'طلب شراء جديد للمخزن الرئيسي']),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _submitRequisition,
                    icon: const Icon(Icons.send, size: 16),
                    label: const Text('إرسال للمدير والمحاسب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F6224),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'طلب طلبية شراء جديدة للمخزن الرئيسي عند انتهاء/نقص العلاج',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF800020),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'سيتم توجيه هذا الطلب للإدارة العامة لتحديد الموردين والأسعار والتحويل للمحاسبة للشراء.',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                      ),
                      const SizedBox(height: 24),

                      TextField(
                        controller: _notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات وتفاصيل الاحتياج بالمخزن الرئيسي',
                          hintText: 'أدخل أي ملاحظات تود توجيهها للمدير العام والمحاسب...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 28),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('قائمة الأدوية المطلوبة:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                          ElevatedButton.icon(
                            onPressed: _addItem,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('إضافة دواء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800020), foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1),
                            1: FlexColumnWidth(4),
                            2: FlexColumnWidth(3),
                            3: FlexColumnWidth(1),
                          },
                          border: TableBorder.symmetric(inside: const BorderSide(color: Color(0xFFF0F0F0))),
                          children: [
                            TableRow(
                              decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
                              children: const [
                                Padding(padding: EdgeInsets.all(12), child: Text('#', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('اسم الدواء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('الكمية المطلوبة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                Padding(padding: EdgeInsets.all(12), child: Text('حذف', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                              ],
                            ),
                            ...List.generate(_items.length, (idx) {
                              final item = _items[idx];
                              return TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.all(14), child: Text('${idx + 1}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR'))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text(item['name'] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  Padding(padding: const EdgeInsets.all(14), child: Text('${item['requestedQty']} عبوة', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', color: Color(0xFF800020), fontWeight: FontWeight.bold))),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      onPressed: () => setState(() => _items.removeAt(idx)),
                                    ),
                                  ),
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
