import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class PharmacyPurchaseOrdersScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> order) onSelectOrder;

  const PharmacyPurchaseOrdersScreen({
    super.key,
    required this.onSelectOrder,
  });

  @override
  State<PharmacyPurchaseOrdersScreen> createState() => _PharmacyPurchaseOrdersScreenState();
}

class _PharmacyPurchaseOrdersScreenState extends State<PharmacyPurchaseOrdersScreen> {
  String _searchQuery = '';
  String _filterType = 'فواتير قيد الانتظار';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  static const int _perPage = 15;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showCreateDirectInvoiceModal(BuildContext context) {
    final clientNameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final animalNameCtrl = TextEditingController();
    final speciesCtrl = TextEditingController(text: 'كلب');

    List<Map<String, dynamic>> selectedMedicines = [
      {'name': 'بانادول 500 ملغ أقراص', 'qty': 1, 'unitPrice': 170.0, 'total': 170.0},
    ];

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          double totalSum = selectedMedicines.fold(0.0, (sum, item) => sum + (item['total'] as double));

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_shopping_cart, color: Color(0xFF2E7D32)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إنشاء فاتورة شراء مباشرة (توجه المريض للصيدلية)',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'صرف أدوية وتطعيمات مباشرة للعميل بدون حجز سابق في العيادة',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 580,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. بيانات العميل والحيوان',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: clientNameCtrl,
                              decoration: const InputDecoration(labelText: 'اسم العميل *', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              decoration: const InputDecoration(labelText: 'رقم الهاتف *', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: animalNameCtrl,
                              decoration: const InputDecoration(labelText: 'اسم الحيوان', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: speciesCtrl,
                              decoration: const InputDecoration(labelText: 'الفصيلة (كلب / قطة / خيل / إلخ)', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '2. الأدوية والمنتجات المطلوبة',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setModalState(() {
                                selectedMedicines.add({
                                  'name': 'أموكسيسيلين 250 ملغ',
                                  'qty': 1,
                                  'unitPrice': 110.0,
                                  'total': 110.0,
                                });
                              });
                            },
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('إضافة دواء آخَر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: selectedMedicines.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final med = entry.value;
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: idx == selectedMedicines.length - 1 ? 0 : 1)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(med['name'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.red),
                                          onPressed: () {
                                            if (med['qty'] > 1) {
                                              setModalState(() {
                                                med['qty']--;
                                                med['total'] = med['qty'] * (med['unitPrice'] as double);
                                              });
                                            }
                                          },
                                        ),
                                        Text('${med['qty']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline, size: 18, color: Colors.green),
                                          onPressed: () {
                                            setModalState(() {
                                              med['qty']++;
                                              med['total'] = med['qty'] * (med['unitPrice'] as double);
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text('${med['total']} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Colors.green, fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                    onPressed: () {
                                      if (selectedMedicines.length > 1) {
                                        setModalState(() => selectedMedicines.removeAt(idx));
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('الإجمالي الفعلي للشراء:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                            Text('$totalSum ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    if (clientNameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) return;
                    context.read<VeterinaryProvider>().addDirectPharmacyOrder(
                          clientName: clientNameCtrl.text,
                          phone: phoneCtrl.text,
                          animalName: animalNameCtrl.text.isEmpty ? 'حيوان أليف' : animalNameCtrl.text,
                          species: speciesCtrl.text.isEmpty ? 'كلب' : speciesCtrl.text,
                          medicines: selectedMedicines,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم إنشاء فاتورة الشراء المباشرة بنجاح')),
                    );
                  },
                  child: const Text('إصدار الفاتورة وصرفها'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final orders = provider.pharmacyOrdersList;

    final filtered = orders.where((item) {
      final q = _searchQuery.toLowerCase();
      final name = item['clientName'].toString().toLowerCase();
      final phone = item['phone'].toString().toLowerCase();
      final booking = item['bookingNo'].toString().toLowerCase();
      final matchesSearch = name.contains(q) || phone.contains(q) || booking.contains(q);

      if (_filterType == 'فواتير قيد الانتظار') {
        return matchesSearch && item['status'] == 'قيد الانتظار';
      } else if (_filterType == 'تم الصرف') {
        return matchesSearch && item['status'] == 'تم الصرف';
      }
      return matchesSearch;
    }).toList();

    // Pagination
    final totalPages = (filtered.length / _perPage).ceil().clamp(1, 99);
    final startIdx = (_currentPage - 1) * _perPage;
    final endIdx = (startIdx + _perPage).clamp(0, filtered.length);
    final pagedItems = startIdx < filtered.length ? filtered.sublist(startIdx, endIdx) : <Map<String, dynamic>>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Header Bar exactly like screenshot 2
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  const ErpBreadcrumb(items: ['الصيدلية', 'طلبات الشراء']),
                  const Spacer(),

                  // Search Bar
                  Container(
                    width: 220,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'بحث باسم العميل أو التليفون...',
                        hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                        prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textGray),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Filter Dropdown: فواتير قيد الانتظار / الكل / تم الصرف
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
                        value: _filterType,
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                        items: const [
                          DropdownMenuItem(value: 'فواتير قيد الانتظار', child: Text('فواتير قيد الانتظار')),
                          DropdownMenuItem(value: 'تم الصرف', child: Text('فواتير تم صرفها')),
                          DropdownMenuItem(value: 'الكل', child: Text('جميع الفواتير والطلبات')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _filterType = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Button: إنشاء فاتورة جديدة (توجه مباشر للصيدلية)
                  ElevatedButton.icon(
                    onPressed: () => _showCreateDirectInvoiceModal(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('إنشاء فاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),

            // Content Grid of Cards (Matching screenshot 2!)
            Expanded(
              child: pagedItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          const Text(
                            'لا توجد طلبات شراء مطابقة حالياً',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: AppColors.textGray),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final double availableWidth = constraints.maxWidth;
                              int crossAxisCount = 5;
                              if (availableWidth < 700) {
                                crossAxisCount = 1;
                              } else if (availableWidth < 1000) {
                                crossAxisCount = 2;
                              } else if (availableWidth < 1300) {
                                crossAxisCount = 3;
                              } else if (availableWidth < 1600) {
                                crossAxisCount = 4;
                              }

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 1.6,
                                ),
                                itemCount: pagedItems.length,
                                itemBuilder: (context, idx) {
                                  final item = pagedItems[idx];
                                  return _buildPatientOrderCard(context, item);
                                },
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // Bottom Pagination Controls
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                                child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                              ),
                              const SizedBox(width: 8),
                              ...List.generate(totalPages > 5 ? 5 : totalPages, (i) {
                                final pageNum = i + 1;
                                final isSelected = pageNum == _currentPage;
                                return GestureDetector(
                                  onTap: () => setState(() => _currentPage = pageNum),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white : Colors.transparent,
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(color: isSelected ? const Color(0xFF800020) : Colors.grey.shade300),
                                    ),
                                    child: Text(
                                      '$pageNum',
                                      style: TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 12,
                                        color: isSelected ? const Color(0xFF800020) : AppColors.textDark,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                                child: const Text('التالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                              ),
                            ],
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

  Widget _buildPatientOrderCard(BuildContext context, Map<String, dynamic> item) {
    final bool isDirect = item['source'].toString().contains('مباشر');
    final String status = item['status'] ?? 'قيد الانتظار';

    return InkWell(
      onTap: () => widget.onSelectOrder(item),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Header: Avatar & Client Name & Phone
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                  child: const Icon(Icons.person, size: 20, color: Color(0xFF800020)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['clientName'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      Text(
                        item['phone'],
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Reservation ID & Source Tag
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('رقم الحجز : ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    Text(
                      '${item['bookingNo']}',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDirect ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isDirect ? 'توجه مباشر' : 'تحويل عيادة',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 10,
                      color: isDirect ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            // Footer: Patient Name & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.pets, size: 14, color: AppColors.textGray),
                    const SizedBox(width: 4),
                    Text(
                      '${item['animalName']}',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                    ),
                  ],
                ),
                Text(
                  status,
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 11,
                    color: status == 'تم الصرف'
                        ? const Color(0xFF2E7D32)
                        : status == 'ملغاة'
                            ? Colors.red
                            : const Color(0xFF800020),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
