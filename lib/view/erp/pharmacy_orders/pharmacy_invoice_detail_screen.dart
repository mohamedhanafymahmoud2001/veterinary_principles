import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class PharmacyInvoiceDetailScreen extends StatefulWidget {
  final Map<String, dynamic> orderData;
  final VoidCallback onBack;

  const PharmacyInvoiceDetailScreen({
    super.key,
    required this.orderData,
    required this.onBack,
  });

  @override
  State<PharmacyInvoiceDetailScreen> createState() => _PharmacyInvoiceDetailScreenState();
}

class _PharmacyInvoiceDetailScreenState extends State<PharmacyInvoiceDetailScreen> {
  late Map<String, dynamic> _currentOrder;

  @override
  void initState() {
    super.initState();
    _currentOrder = Map<String, dynamic>.from(widget.orderData);
  }

  void _dispenseOrder() {
    final orderId = _currentOrder['id'].toString();
    context.read<VeterinaryProvider>().dispensePharmacyOrder(orderId);
    setState(() {
      _currentOrder['status'] = 'تم الصرف';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم صرف الفاتورة بنجاح وتحديث مخزون الصيدلية'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _cancelOrder() {
    final orderId = _currentOrder['id'].toString();
    context.read<VeterinaryProvider>().cancelPharmacyOrder(orderId);
    setState(() {
      _currentOrder['status'] = 'ملغاة';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إلغاء الفاتورة'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _transferTo(String destination) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تحويل الحالة والمريض إلى $destination بنجاح'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String status = _currentOrder['status'] ?? 'قيد الانتظار';
    final vitals = _currentOrder['vitals'] as List? ?? [];
    final operations = _currentOrder['medicalOperations'] as List? ?? [];
    final tests = _currentOrder['labTests'] as List? ?? [];
    final medicines = _currentOrder['prescribedMedicines'] as List? ?? [];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Bar with Actions matching Screenshot 1
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                    onPressed: widget.onBack,
                  ),
                  const ErpBreadcrumb(items: ['الصيدلية', 'طلبات الشراء', 'تفاصيل الفاتورة']),
                  const Spacer(),

                  // Top Action Buttons
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: status == 'تم الصرف' ? null : _dispenseOrder,
                    child: const Text('صرف الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF800020),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: status == 'ملغاة' ? null : _cancelOrder,
                    child: const Text('إلغاء الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: () => _transferTo('العيادة / الطبيب'),
                    child: const Text('توجه للطبيب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: () => _transferTo('المعمل'),
                    child: const Text('توجه للمعمل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: () => _transferTo('الاستقبال'),
                    child: const Text('توجه للإستقبال', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                  const SizedBox(width: 12),

                  // Search input
                  Container(
                    width: 140,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: const TextField(
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                      decoration: InputDecoration(
                        hintText: 'بحث...',
                        hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                        prefixIcon: Icon(Icons.search, size: 16, color: AppColors.textGray),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Print PDF Button
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.picture_as_pdf, size: 14),
                    label: const Text('طباعة Pdf', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF800020),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Body (Vitals, Diagnosis, Operations, Prescribed Medicines)
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Invoice ID Header Card
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('ID : ${_currentOrder['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 2),
                                    Text('Date : ${_currentOrder['date']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text('مختبر المبادئ البيطري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF800020))),
                                        const Text('AL - MABADI VETERINARY LAP', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                      ],
                                    ),
                                    const SizedBox(width: 10),
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                                      child: const Icon(Icons.pets, color: Color(0xFF800020), size: 20),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Section 1: علامات حيوية أولية
                          _buildSectionContainer(
                            title: 'علامات حيوية أولية :',
                            badgeText: '20',
                            child: vitals.isEmpty
                                ? const Text('لا توجد علامات حيوية مدخلة', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 12))
                                : Table(
                                    border: TableBorder.all(color: Colors.grey.shade200),
                                    columnWidths: const {
                                      0: FlexColumnWidth(1),
                                      1: FlexColumnWidth(3),
                                      2: FlexColumnWidth(2),
                                      3: FlexColumnWidth(2),
                                      4: FlexColumnWidth(1),
                                    },
                                    children: [
                                      TableRow(
                                        decoration: BoxDecoration(color: Colors.grey.shade50),
                                        children: const [
                                          Padding(padding: EdgeInsets.all(8), child: Text('الرقم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('الكشف الأولي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('قراءة الجهاز', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('الوحدة القياسية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('إجراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                        ],
                                      ),
                                      ...vitals.map(
                                        (v) => TableRow(
                                          children: [
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${v['id']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${v['name']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${v['val']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${v['unit']}')),
                                            const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.delete_outline, color: Colors.red, size: 18)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),

                          const SizedBox(height: 16),

                          // Section 2: التشخيص الطبي
                          _buildSectionContainer(
                            title: 'التشخيص الطبي :',
                            badgeText: '10',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('نوع الكشف :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF800020))),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFAFAFA),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: Text(
                                    _currentOrder['diagnosis'] ?? 'لا يوجد تشخيص مدون.',
                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, height: 1.6),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Section 3: عملية طبية
                          _buildSectionContainer(
                            title: 'عملية طبية :',
                            badgeText: '1100',
                            child: operations.isEmpty
                                ? const Text('لا توجد عمليات طبية مطلوبة', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 12))
                                : Table(
                                    border: TableBorder.all(color: Colors.grey.shade200),
                                    children: [
                                      TableRow(
                                        decoration: BoxDecoration(color: Colors.grey.shade50),
                                        children: const [
                                          Padding(padding: EdgeInsets.all(8), child: Text('الرقم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('نوع العملية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('تاريخ العملية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('التكلفة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('حالة العملية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                          Padding(padding: EdgeInsets.all(8), child: Text('إجراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                        ],
                                      ),
                                      ...operations.map(
                                        (op) => TableRow(
                                          children: [
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${op['id']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${op['name']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${op['date']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${op['cost']}')),
                                            Padding(padding: const EdgeInsets.all(8), child: Text('${op['status']}', style: const TextStyle(color: Colors.green))),
                                            const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.delete_outline, color: Colors.red, size: 18)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),

                          const SizedBox(height: 16),

                          // Section 4: الأدوية والعلاجات الموصوفة للصرف من الصيدلية
                          _buildSectionContainer(
                            title: 'الأدوية والمستحضرات المطلوبة للشراء والصرف :',
                            badgeText: '${_currentOrder['grandTotal']}',
                            child: medicines.isEmpty
                                ? const Text('لا توجد أدوية موصوفة بالفاتورة حالياً', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 12))
                                : Column(
                                    children: [
                                      Table(
                                        border: TableBorder.all(color: Colors.grey.shade200),
                                        columnWidths: const {
                                          0: FlexColumnWidth(1),
                                          1: FlexColumnWidth(4),
                                          2: FlexColumnWidth(2),
                                          3: FlexColumnWidth(2),
                                          4: FlexColumnWidth(2),
                                        },
                                        children: [
                                          TableRow(
                                            decoration: BoxDecoration(color: Colors.grey.shade50),
                                            children: const [
                                              Padding(padding: EdgeInsets.all(8), child: Text('م', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                              Padding(padding: EdgeInsets.all(8), child: Text('اسم الدواء / العلاج', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                              Padding(padding: EdgeInsets.all(8), child: Text('الكمية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                              Padding(padding: EdgeInsets.all(8), child: Text('سعر الوحدة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                              Padding(padding: EdgeInsets.all(8), child: Text('الإجمالي (ر.س)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
                                            ],
                                          ),
                                          ...medicines.asMap().entries.map(
                                                (e) => TableRow(
                                                  children: [
                                                    Padding(padding: const EdgeInsets.all(8), child: Text('${e.key + 1}')),
                                                    Padding(padding: const EdgeInsets.all(8), child: Text('${e.value['name']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                                    Padding(padding: const EdgeInsets.all(8), child: Text('${e.value['qty']}')),
                                                    Padding(padding: const EdgeInsets.all(8), child: Text('${e.value['unitPrice']}')),
                                                    Padding(padding: const EdgeInsets.all(8), child: Text('${e.value['total']}', style: const TextStyle(fontFamily: 'TajawalM', color: Colors.green, fontWeight: FontWeight.bold))),
                                                  ],
                                                ),
                                              ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Right Sidebar: Patient Visit Data (Matching Screenshot 1)
                  Container(
                    width: 280,
                    margin: const EdgeInsets.only(top: 20, left: 20, bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'بيانات الزيارة الحالية :',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
                          ),
                          const SizedBox(height: 12),

                          // Client card info
                          const Text('العميل :', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF800020))),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                                child: const Icon(Icons.person, color: Color(0xFF800020), size: 20),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_currentOrder['clientName'] ?? '', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                    Text(_currentOrder['phone'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              Text('رقم الحجز : ${_currentOrder['bookingNo']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green)),
                            ],
                          ),

                          const Divider(height: 24),

                          // Animal Card Info
                          const Text('الحيوان :', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF800020))),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.grey.shade200,
                                child: const Icon(Icons.pets, color: Colors.black87, size: 18),
                              ),
                              const SizedBox(width: 8),
                              Text(_currentOrder['animalName'] ?? '', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)),
                                child: Text(_currentOrder['gender'] ?? 'ذكر', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green)),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          _buildInfoRow('الفصيلة :', _currentOrder['species'] ?? 'كلب'),
                          _buildInfoRow('السلالة :', _currentOrder['breed'] ?? 'كلب بولدوغ'),
                          _buildInfoRow('تاريخ الولادة :', _currentOrder['birthDate'] ?? '1 / 5 / 2022'),
                          _buildInfoRow('العمر :', _currentOrder['age'] ?? '4 سنوات'),
                          _buildInfoRow('الوزن :', _currentOrder['weight'] ?? '23 كيلوجرام'),
                          _buildInfoRow('اللون :', _currentOrder['color'] ?? 'بني مخضر'),
                          _buildInfoRow('الحساسية :', _currentOrder['allergies'] ?? 'لا يوجد'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required String badgeText,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF800020)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF800020))),
          const SizedBox(height: 2),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(value, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark)),
          ),
        ],
      ),
    );
  }
}
