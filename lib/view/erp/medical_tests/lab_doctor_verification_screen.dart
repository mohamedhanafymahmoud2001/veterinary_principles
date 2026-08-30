import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';

class LabDoctorVerificationScreen extends StatefulWidget {
  const LabDoctorVerificationScreen({super.key});

  @override
  State<LabDoctorVerificationScreen> createState() => _LabDoctorVerificationScreenState();
}

class _LabDoctorVerificationScreenState extends State<LabDoctorVerificationScreen> {
  String _filterStatus = 'pending'; // 'pending', 'approved', 'all'
  String _searchQuery = '';
  // ignore: unused_field
  LabSampleOrder? _selectedOrder;

  final TextEditingController _doctorNotesCtrl = TextEditingController();
  final TextEditingController _doctorNameCtrl = TextEditingController(text: 'د. طارق الحكيم (استشاري التحاليل البيطرية)');

  @override
  void dispose() {
    _doctorNotesCtrl.dispose();
    _doctorNameCtrl.dispose();
    super.dispose();
  }

  void _openVerificationDialog(BuildContext context, LabSampleOrder order) {
    setState(() {
      _selectedOrder = order;
      _doctorNotesCtrl.text = order.pathologistNotes ?? '';
    });

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 820, maxHeight: 700),
              width: MediaQuery.of(context).size.width * 0.9,
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dialog Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'اعتماد ومراجعة نتائج التحليل - باركود: ${order.barcode}',
                                style: const TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                'العميل/المريض: ${order.patientName} (${order.speciesOrType}) | رقم الفاتورة: ${order.invoiceId}',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textGray),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  // Machine Info Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.memory_rounded, color: Colors.blueGrey, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'جهاز المصدر: ${order.deviceName}',
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                            ),
                          ],
                        ),
                        Text(
                          'نوع الفحص: ${order.testCategory}',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Parameter Table
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: ListView(
                          children: [
                            Container(
                              color: Colors.grey.shade100,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: Row(
                                children: const [
                                  Expanded(flex: 3, child: Text('اسم المعامل / التحليل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                  Expanded(flex: 2, child: Text('النتيجة من الجهاز', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                  Expanded(flex: 2, child: Text('الوحدة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                  Expanded(flex: 3, child: Text('المعدل الطبيعي (Ref Range)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                  Expanded(flex: 2, child: Text('التشخيص والتقييم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                ],
                              ),
                            ),
                            ...order.results.map((param) {
                              final st = param.status;
                              Color statusBg = Colors.green.shade50;
                              Color statusFg = Colors.green.shade800;
                              String statusLabel = 'طبيعي Normal';

                              if (st == ParameterStatus.high) {
                                statusBg = Colors.amber.shade50;
                                statusFg = Colors.amber.shade900;
                                statusLabel = 'مرتفع High ⬆';
                              } else if (st == ParameterStatus.critical) {
                                statusBg = Colors.red.shade50;
                                statusFg = Colors.red.shade900;
                                statusLabel = 'حرج Critical 🚨';
                              } else if (st == ParameterStatus.low) {
                                statusBg = Colors.orange.shade50;
                                statusFg = Colors.orange.shade900;
                                statusLabel = 'منخفض Low ⬇';
                              }

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(param.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                                          Text(param.nameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 70,
                                            height: 34,
                                            child: TextField(
                                              controller: TextEditingController(text: param.value.toString()),
                                              keyboardType: TextInputType.number,
                                              style: TextStyle(
                                                fontFamily: 'TajawalM',
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: st == ParameterStatus.normal ? AppColors.textDark : statusFg,
                                              ),
                                              decoration: InputDecoration(
                                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                              ),
                                              onChanged: (v) {
                                                final val = double.tryParse(v);
                                                if (val != null) {
                                                  param.value = val;
                                                  setS(() {});
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(flex: 2, child: Text(param.unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        '${param.minRef} - ${param.maxRef}',
                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusBg,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          statusLabel,
                                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusFg, fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Pathologist Notes & Doctor Signature
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _doctorNotesCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'ملاحظات الطبيب البيطري للتقرير النهائي',
                            hintText: 'أدخل أي تعليق تشخيصي بيطري إضافي لصاحب الحيوان...',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _doctorNameCtrl,
                          decoration: InputDecoration(
                            labelText: 'اسم الطبيب البيطري المعتمد',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Submit Approval Action
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM')),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          ctx.read<LabProvider>().approveSampleOrder(
                            order.id,
                            _doctorNameCtrl.text.trim(),
                            _doctorNotesCtrl.text.trim(),
                          );
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                        label: const Text(
                          'تأكيد واعتماد التحليل وإصدار التقرير البيطري للفاتورة',
                          style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontWeight: FontWeight.bold),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final allOrders = labProv.orders;

    final filtered = allOrders.where((order) {
      if (_filterStatus == 'pending' && order.status != SampleStatus.pendingApproval) return false;
      if (_filterStatus == 'approved' && order.status != SampleStatus.approved) return false;

      final query = _searchQuery.toLowerCase();
      return order.patientName.toLowerCase().contains(query) ||
          order.barcode.toLowerCase().contains(query) ||
          order.invoiceId.toLowerCase().contains(query);
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & Filter Bar
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'محطة اعتماد ومراجعة الطبيب البيطري للتحاليل (Veterinary Verification Workbench)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'مراجعة وتأكيد القيم القادمة من أجهزة CBC والكيمياء الحيوية قبل اعتمادها ونشرها بالفاتورة البيطرية',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ],
                ),

                // Status Tabs
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildFilterChip('بانتظار الاعتماد (${labProv.pendingApprovalOrders.length})', 'pending'),
                    _buildFilterChip('المعتمدة (${labProv.approvedOrders.length})', 'approved'),
                    _buildFilterChip('الكل (${allOrders.length})', 'all'),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Search Bar
            SizedBox(
              width: 380,
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: InputDecoration(
                  hintText: 'بحث باسم المريض/العميل، الباركود، أو رقم الفاتورة...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textGray),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Orders Table / Grid
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textGray),
                          SizedBox(height: 12),
                          Text('لا توجد نتائج تحاليل مطابقة بحاجة للاعتماد حالياً', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, idx) {
                        final order = filtered[idx];
                        final isApproved = order.status == SampleStatus.approved;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isApproved ? Colors.green.shade300 : AppColors.primary.withValues(alpha: 0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 3)),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Barcode Icon Box
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isApproved ? Colors.green.shade50 : AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isApproved ? Icons.verified_rounded : Icons.qr_code_scanner_rounded,
                                  color: isApproved ? Colors.green.shade700 : AppColors.primary,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Info Column
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          order.patientName,
                                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                                          child: Text(order.speciesOrType, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'الباركود: ${order.barcode} | الفاتورة: ${order.invoiceId} | الطبيب المعالج: ${order.doctorName}',
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                    ),
                                  ],
                                ),
                              ),

                              // Test Type & Device
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(order.testCategory, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary)),
                                    const SizedBox(height: 4),
                                    Text(order.deviceName, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),

                              // Status Pill
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isApproved ? Colors.green.shade50 : Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: isApproved ? Colors.green.shade300 : Colors.amber.shade400),
                                ),
                                child: Text(
                                  isApproved ? 'معتمد ✅' : 'قيد المراجعة ⏳',
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 12,
                                    color: isApproved ? Colors.green.shade800 : Colors.amber.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 16),

                              // Action Button
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isApproved ? Colors.grey.shade800 : AppColors.primary,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onPressed: () => _openVerificationDialog(context, order),
                                icon: Icon(isApproved ? Icons.visibility_rounded : Icons.edit_note_rounded, color: Colors.white, size: 16),
                                label: Text(
                                  isApproved ? 'معاينة التقرير' : 'مراجعة واعتماد',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 12,
          color: isSelected ? Colors.white : AppColors.textDark,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.grey.shade200,
      onSelected: (_) => setState(() => _filterStatus = value),
    );
  }
}
