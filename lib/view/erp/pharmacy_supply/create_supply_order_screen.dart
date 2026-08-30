import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class CreateSupplyOrderScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onSubmitted;

  const CreateSupplyOrderScreen({
    super.key,
    required this.onBack,
    required this.onSubmitted,
  });

  @override
  State<CreateSupplyOrderScreen> createState() => _CreateSupplyOrderScreenState();
}

class _CreateSupplyOrderScreenState extends State<CreateSupplyOrderScreen> {
  final List<Map<String, dynamic>> _items = [
    {'name': 'Amoxicillin', 'qty': 250, 'unit': 'وحدة', 'batchNo': '1291'},
    {'name': 'Amoxicillin', 'qty': 250, 'unit': 'وحدة', 'batchNo': '1291'},
  ];

  late String _orderId;
  late String _orderDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _orderId = '1231-0981-1209-${now.millisecond.toString().padLeft(4, '0')}';
    _orderDate = '${now.day} - ${now.month} - ${now.year}';
  }

  void _addItem() {
    final provider = context.read<VeterinaryProvider>();
    final products = provider.pharmacyProductsList;
    String selectedProduct = products.isNotEmpty ? products.first['name'] : 'Amoxicillin';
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
                  'إضافة علاج لطلب الإمداد',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedProduct,
                  decoration: const InputDecoration(
                    labelText: 'اسم العلاج / المنتج',
                    border: OutlineInputBorder(),
                  ),
                  items: products.map((p) {
                    return DropdownMenuItem<String>(
                      value: p['name'].toString(),
                      child: Text(p['name'].toString(), style: const TextStyle(fontFamily: 'TajawalR')),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) selectedProduct = val;
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'الكمية المطلوبة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('إلغاء'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F6224),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        final qty = int.tryParse(qtyCtrl.text.trim()) ?? 100;
                        setState(() {
                          _items.add({
                            'name': selectedProduct,
                            'qty': qty,
                            'unit': 'وحدة',
                            'batchNo': '1291',
                          });
                        });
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

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _submitOrder() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إضافة علاج واحد على الأقل')),
      );
      return;
    }

    final provider = context.read<VeterinaryProvider>();
    provider.addSupplyOrder(
      _orderId,
      'مختبر المبادئ البيطري',
      'حفر الباطن - حي الصناعية',
      '0593347161',
      List<Map<String, dynamic>>.from(_items),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إرسال طلب الإمداد للمخزن الرئيسي بنجاح'),
        backgroundColor: Color(0xFF0F6224),
      ),
    );
    widget.onSubmitted();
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
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: widget.onBack,
                  ),
                  const SizedBox(width: 8),
                  const ErpBreadcrumb(items: ['الصيدلية', 'مخزون الصيدلية', 'إنشاء طلب توريد']),
                  const Spacer(),
                  // Print PDF Button
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('جاري طباعة ملف PDF...')),
                      );
                    },
                    icon: const Icon(Icons.print_outlined, size: 16),
                    label: const Text('طباعة Pdf', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF800020),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Send Order Button
                  ElevatedButton.icon(
                    onPressed: _submitOrder,
                    icon: const Icon(Icons.send_outlined, size: 16),
                    label: const Text('إرسال الطلب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F6224),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Document Header info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ID : $_orderId',
                                style: const TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Date : $_orderDate',
                                style: const TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 13,
                                  color: AppColors.textGray,
                                ),
                              ),
                            ],
                          ),

                          // Pharmacy / Lab Branding Header matching Screenshot 2
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: const [
                                  Text(
                                    'مختبر المبادئ البيطري',
                                    style: TextStyle(
                                      fontFamily: 'TajawalM',
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'AL - MABADI VETERINARY LAB',
                                    style: TextStyle(
                                      fontFamily: 'TajawalR',
                                      fontSize: 10,
                                      color: AppColors.textGray,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF800020).withValues(alpha: 0.1),
                                ),
                                child: const Icon(Icons.pets, color: Color(0xFF800020), size: 24),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Section Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            ': علاج الصيدلية',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF800020),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _addItem,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('إضافة صنف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF800020),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Table Matching Screenshot 2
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
                            3: FlexColumnWidth(1.5),
                          },
                          border: TableBorder.symmetric(
                            inside: const BorderSide(color: Color(0xFFF0F0F0), width: 1),
                          ),
                          children: [
                            // Header Row
                            TableRow(
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAFAFA),
                              ),
                              children: const [
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  child: Text('الرقم', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  child: Text('المنتج', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  child: Text('الكمية', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  child: Text('إجراء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
                                ),
                              ],
                            ),

                            // Data Rows
                            ...List.generate(_items.length, (idx) {
                              final item = _items[idx];
                              return TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    child: Text(
                                      '${idx + 1}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                    child: Text(
                                      item['name'] ?? '',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${item['unit']}',
                                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Color(0xFF800020)),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: const Color(0xFF0F6224)),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            '${item['qty']}',
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F6224)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: Center(
                                      child: InkWell(
                                        onTap: () => _removeItem(idx),
                                        borderRadius: BorderRadius.circular(20),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.red.shade300),
                                          ),
                                          child: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                                        ),
                                      ),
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
